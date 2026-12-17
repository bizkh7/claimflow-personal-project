package com.claimflow.service;

import com.claimflow.dto.DashboardSummaryDTO;
import com.claimflow.dto.IncidentCaseDTO;
import com.claimflow.mapper.IncidentCaseMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;

@Service
@RequiredArgsConstructor
public class IncidentCaseService {

    private static final DateTimeFormatter VISIT_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final IncidentCaseMapper incidentCaseMapper;

    public DashboardSummaryDTO getDashboardSummary(Long investigatorId) {
        return incidentCaseMapper.getDashboardSummary(investigatorId);
    }

    public int countCases(String keyword, String status, String slaFilter,
                          Long companyId, Long investigatorId, String incidentType) {
        return incidentCaseMapper.countCases(keyword, status, slaFilter, companyId, investigatorId, incidentType);
    }

    public List<IncidentCaseDTO> findCasesPage(String keyword, String status, String slaFilter,
                                               Long companyId, Long investigatorId, String incidentType,
                                               int page, int pageSize) {
        int offset = Math.max(0, (page - 1) * pageSize);
        return incidentCaseMapper.findCasesPage(keyword, status, slaFilter, companyId, investigatorId, incidentType, offset, pageSize);
    }

    public List<IncidentCaseDTO> findUrgentCases(Long investigatorId, int limit) {
        return incidentCaseMapper.findUrgentCases(investigatorId, limit);
    }

    public IncidentCaseDTO findById(Long caseId) {
        return incidentCaseMapper.findById(caseId);
    }

    @Transactional
    public Long registerCase(IncidentCaseDTO incidentCase) {
        validateCaseAndSchedule(incidentCase, null);
        incidentCase.setCaseNumber(generateNextCaseNumber());
        incidentCase.setStatus("RECEIVED");
        if (incidentCase.getLocationJa() == null || incidentCase.getLocationJa().isBlank()) {
            incidentCase.setLocationJa(incidentCase.getLocation());
        }
        if (incidentCase.getSummaryJa() == null || incidentCase.getSummaryJa().isBlank()) {
            incidentCase.setSummaryJa(incidentCase.getSummary());
        }
        incidentCaseMapper.insert(incidentCase);
        return incidentCase.getCaseId();
    }

    @Transactional
    public void updateCase(IncidentCaseDTO incidentCase) {
        IncidentCaseDTO existing = incidentCaseMapper.findById(incidentCase.getCaseId());
        if (existing == null) {
            throw new IllegalArgumentException("존재하지 않는 사건입니다 / 案件が存在しません");
        }
        if ("APPROVED".equals(existing.getStatus())) {
            throw new IllegalStateException("심사 승인(종결)된 사건은 수정할 수 없습니다 / 承認完了済みの案件は修正できません");
        }
        validateCaseAndSchedule(incidentCase, incidentCase.getCaseId());
        incidentCaseMapper.update(incidentCase);
    }

    @Transactional
    public void deleteCase(Long caseId) {
        IncidentCaseDTO existing = incidentCaseMapper.findById(caseId);
        if (existing != null && "APPROVED".equals(existing.getStatus())) {
            throw new IllegalStateException("심사 승인(종결)된 사건은 삭제할 수 없습니다 / 承認完了済みの案件は削除できません");
        }
        incidentCaseMapper.delete(caseId);
    }

    private void validateCaseAndSchedule(IncidentCaseDTO c, Long excludeCaseId) {
        if (c.getIncidentDate() == null) {
            throw new IllegalArgumentException("사고발생일을 입력하세요 / 事故発生日を入力してください");
        }
        if (c.getIncidentDate().isAfter(LocalDate.now())) {
            throw new IllegalArgumentException("사고발생일은 미래 날짜일 수 없습니다 / 事故発生日に未来日は指定できません");
        }
        if (c.getDueDate() == null || c.getDueDate().isBefore(c.getIncidentDate())) {
            throw new IllegalArgumentException("제출마감일은 사고발생일 이후여야 합니다 / 提出期限日は事故発生日以降に設定してください");
        }
        if (c.getClaimedAmount() == null || c.getClaimedAmount() < 0) {
            c.setClaimedAmount(0L);
        }

        // 현장조사 방문 예정일시 유효성 및 동일 조사관 중복 일정 차단
        if (c.getVisitStart() != null || c.getVisitEnd() != null) {
            if (c.getVisitStart() == null || c.getVisitEnd() == null) {
                throw new IllegalArgumentException("현장방문 시작일시와 종료일시를 모두 입력하세요 / 訪問開始・終了日時を両方入力してください");
            }
            if (!c.getVisitEnd().isAfter(c.getVisitStart())) {
                throw new IllegalArgumentException("현장방문 종료일시는 시작일시 이후여야 합니다 / 訪問終了日時は開始日時より後に設定してください");
            }
            List<IncidentCaseDTO> overlaps = incidentCaseMapper.findOverlappingSchedules(
                    c.getInvestigatorId(), c.getVisitStart(), c.getVisitEnd(), excludeCaseId);
            if (!overlaps.isEmpty()) {
                IncidentCaseDTO conflict = overlaps.get(0);
                String timeWindow = conflict.getVisitStart().format(VISIT_FMT) + " ~ "
                        + conflict.getVisitEnd().format(DateTimeFormatter.ofPattern("HH:mm"));
                throw new IllegalArgumentException(
                        "[일정 중복 / 日程重複] 담당 조사관에게 이미 겹치는 현장조사 일정이 있습니다: "
                                + conflict.getCaseNumber() + " (" + timeWindow + ")"
                );
            }
        }
    }

    private String generateNextCaseNumber() {
        String maxNo = incidentCaseMapper.findMaxCaseNumber();
        int nextSeq = 101;
        if (maxNo != null && maxNo.startsWith("CLM-2026-")) {
            try {
                nextSeq = Integer.parseInt(maxNo.substring("CLM-2026-".length())) + 1;
            } catch (NumberFormatException ignored) {
            }
        }
        return String.format("CLM-2026-%04d", nextSeq);
    }
}
