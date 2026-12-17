package com.claimflow.service;

import com.claimflow.dto.IncidentCaseDTO;
import com.claimflow.dto.InvestigationReportDTO;
import com.claimflow.dto.ReportPhotoDTO;
import com.claimflow.mapper.IncidentCaseMapper;
import com.claimflow.mapper.InvestigationReportMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class InvestigationReportService {

    private final InvestigationReportMapper reportMapper;
    private final IncidentCaseMapper caseMapper;
    private final FileStorageService fileStorageService;

    public InvestigationReportDTO findByCaseIdWithPhotos(Long caseId) {
        InvestigationReportDTO report = reportMapper.findByCaseId(caseId);
        if (report != null) {
            report.setPhotos(reportMapper.findPhotosByReportId(report.getReportId()));
        }
        return report;
    }

    /**
     * 핵심 업무 규칙 1: 지급인정 보험금 서버 자동 계산
     * 최종 지급인정 보험금 = max(0, round(사정 손해액 × 피보험자 책임비율%) - 자기부담금)
     */
    public long calculateApprovedAmount(long assessedAmount, int liabilityRatio, long deductibleAmount) {
        long liabilityLoss = Math.round(assessedAmount * (liabilityRatio / 100.0));
        return Math.max(0L, liabilityLoss - deductibleAmount);
    }

    @Transactional
    public void saveOrSubmitReport(InvestigationReportDTO formReport,
                                   Long authorId,
                                   boolean isAdmin,
                                   boolean submitForReview,
                                   List<MultipartFile> photoFiles,
                                   String photoCategory,
                                   String photoCaption) {
        IncidentCaseDTO incidentCase = caseMapper.findById(formReport.getCaseId());
        if (incidentCase == null) {
            throw new IllegalArgumentException("존재하지 않는 사건입니다 / 案件が存在しません");
        }
        if ("APPROVED".equals(incidentCase.getStatus())) {
            throw new IllegalStateException("이미 승인 종결된 사건의 보고서는 수정할 수 없습니다 / 承認完了済みの報告書は修正できません");
        }
        if (!isAdmin && !incidentCase.getInvestigatorId().equals(authorId)) {
            throw new IllegalStateException("배당된 담당 조사관만 보고서를 작성할 수 있습니다 / 担当調査員のみ報告書を作成できます");
        }

        // 날짜 및 수치 검증
        if (formReport.getActualVisitDate() == null) {
            throw new IllegalArgumentException("실제 현장조사일을 입력하세요 / 現場調査日を入力してください");
        }
        if (formReport.getActualVisitDate().isBefore(incidentCase.getIncidentDate())) {
            throw new IllegalArgumentException("현장조사일은 사고발생일(" + incidentCase.getIncidentDate() + ") 이전일 수 없습니다 / 現場調査日は事故発生日より前に設定できません");
        }
        long assessed = formReport.getAssessedAmount() != null ? formReport.getAssessedAmount() : 0L;
        int ratio = formReport.getLiabilityRatio() != null ? formReport.getLiabilityRatio() : 100;
        long deductible = formReport.getDeductibleAmount() != null
                ? formReport.getDeductibleAmount()
                : incidentCase.getDefaultDeductibleForType();

        if (assessed < 0 || deductible < 0) {
            throw new IllegalArgumentException("금액은 0원 이상이어야 합니다 / 金額は0以上を入力してください");
        }
        if (ratio < 0 || ratio > 100) {
            throw new IllegalArgumentException("피보험자 책임비율은 0% ~ 100% 사이여야 합니다 / 責任割合は0〜100%で入力してください");
        }

        long approvedAmount = calculateApprovedAmount(assessed, ratio, deductible);
        formReport.setAssessedAmount(assessed);
        formReport.setLiabilityRatio(ratio);
        formReport.setDeductibleAmount(deductible);
        formReport.setApprovedAmount(approvedAmount);
        formReport.setAuthorId(authorId);
        if (submitForReview) {
            formReport.setSubmittedAt(LocalDateTime.now());
        }

        InvestigationReportDTO existing = reportMapper.findByCaseId(formReport.getCaseId());
        Long reportId;
        if (existing == null) {
            reportMapper.insert(formReport);
            reportId = formReport.getReportId();
        } else {
            formReport.setReportId(existing.getReportId());
            reportMapper.update(formReport);
            reportId = existing.getReportId();
        }

        // 다중 현장 증빙 이미지 저장
        if (photoFiles != null) {
            String category = (photoCategory != null && !photoCategory.isBlank()) ? photoCategory : "DAMAGE_SPOT";
            for (MultipartFile file : photoFiles) {
                if (file != null && !file.isEmpty()) {
                    String savedName = fileStorageService.saveImage(file);
                    ReportPhotoDTO photo = new ReportPhotoDTO();
                    photo.setReportId(reportId);
                    photo.setPhotoCategory(category);
                    photo.setOriginalName(file.getOriginalFilename());
                    photo.setSavedName(savedName);
                    photo.setCaption((photoCaption != null && !photoCaption.isBlank())
                            ? photoCaption
                            : file.getOriginalFilename());
                    reportMapper.insertPhoto(photo);
                }
            }
        }

        // 상태 워크플로우 전이: 임시저장 -> INVESTIGATING, 심사요청 제출 -> REVIEW_WAITING
        String nextStatus = submitForReview ? "REVIEW_WAITING" : "INVESTIGATING";
        caseMapper.updateStatus(incidentCase.getCaseId(), nextStatus);
    }

    @Transactional
    public void deletePhoto(Long caseId, Long photoId, Long requesterId, boolean isAdmin) {
        IncidentCaseDTO incidentCase = caseMapper.findById(caseId);
        if (incidentCase == null) {
            return;
        }
        if ("APPROVED".equals(incidentCase.getStatus())) {
            throw new IllegalStateException("승인 종결된 사건의 증빙 사진은 삭제할 수 없습니다 / 承認完了済みの写真は削除できません");
        }
        if (!isAdmin && !incidentCase.getInvestigatorId().equals(requesterId)) {
            throw new IllegalStateException("담당 조사관만 증빙 사진을 삭제할 수 있습니다");
        }
        ReportPhotoDTO photo = reportMapper.findPhotoById(photoId);
        if (photo != null) {
            reportMapper.deletePhoto(photoId);
            fileStorageService.deletePhysicalFileIfNotSample(photo.getSavedName());
        }
    }

    @Transactional
    public void startReview(Long caseId) {
        IncidentCaseDTO incidentCase = caseMapper.findById(caseId);
        if (incidentCase == null) {
            throw new IllegalArgumentException("존재하지 않는 사건입니다");
        }
        if ("APPROVED".equals(incidentCase.getStatus())) {
            throw new IllegalStateException("이미 승인 완료된 사건입니다");
        }
        caseMapper.updateStatus(caseId, "UNDER_REVIEW");
    }

    @Transactional
    public void approveReport(Long caseId, Long reviewerId, String comment) {
        InvestigationReportDTO report = reportMapper.findByCaseId(caseId);
        if (report == null) {
            throw new IllegalStateException("제출된 조사보고서가 없어 승인할 수 없습니다 / 報告書が未提出のため承認できません");
        }
        String finalComment = (comment == null || comment.isBlank())
                ? "현장 증빙 및 손해사정 산출 적정성 확인 완료. 최종 지급 승인합니다. / 現場証憑および査定内容の妥当性を確認し、承認完了とします。"
                : comment.trim();
        reportMapper.updateReview(report.getReportId(), reviewerId, finalComment);
        caseMapper.updateStatus(caseId, "APPROVED");
    }

    @Transactional
    public void requestSupplement(Long caseId, Long reviewerId, String comment) {
        InvestigationReportDTO report = reportMapper.findByCaseId(caseId);
        if (report == null) {
            throw new IllegalStateException("제출된 조사보고서가 없습니다");
        }
        if (comment == null || comment.isBlank()) {
            throw new IllegalArgumentException("보완요청(반려) 사유를 반드시 입력해 주세요 / 補完要請（差戻し）理由を入力してください");
        }
        reportMapper.updateReview(report.getReportId(), reviewerId, comment.trim());
        caseMapper.updateStatus(caseId, "SUPPLEMENT_REQ");
    }
}
