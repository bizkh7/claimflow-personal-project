package com.claimflow.controller;

import com.claimflow.dto.IncidentCaseDTO;
import com.claimflow.dto.InvestigationReportDTO;
import com.claimflow.security.CustomUserDetails;
import com.claimflow.service.IncidentCaseService;
import com.claimflow.service.InsurerCompanyService;
import com.claimflow.service.InvestigationReportService;
import com.claimflow.service.StaffMemberService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;
import java.util.List;

@Controller
@RequiredArgsConstructor
@RequestMapping("/cases")
public class IncidentCaseController {

    private final IncidentCaseService incidentCaseService;
    private final InvestigationReportService reportService;
    private final InsurerCompanyService companyService;
    private final StaffMemberService staffMemberService;

    @GetMapping
    public String list(@RequestParam(defaultValue = "1") int page,
                       @RequestParam(required = false) String keyword,
                       @RequestParam(required = false) String status,
                       @RequestParam(required = false) String slaFilter,
                       @RequestParam(required = false) Long companyId,
                       @RequestParam(required = false) Long investigatorId,
                       @RequestParam(required = false) String incidentType,
                       @RequestParam(required = false) Boolean mine,
                       @AuthenticationPrincipal CustomUserDetails loginUser,
                       Model model) {
        Long effectiveInvestigatorId = investigatorId;
        if (Boolean.TRUE.equals(mine)) {
            effectiveInvestigatorId = loginUser.getMember().getMemberId();
        }

        int pageSize = 8;
        int totalCount = incidentCaseService.countCases(
                keyword, status, slaFilter, companyId, effectiveInvestigatorId, incidentType);
        int totalPage = (int) Math.ceil((double) totalCount / pageSize);
        if (totalPage > 0) {
            page = Math.max(1, Math.min(page, totalPage));
        } else {
            page = 1;
        }

        List<IncidentCaseDTO> cases = incidentCaseService.findCasesPage(
                keyword, status, slaFilter, companyId, effectiveInvestigatorId, incidentType, page, pageSize);

        model.addAttribute("cases", cases);
        model.addAttribute("totalCount", totalCount);
        model.addAttribute("page", page);
        model.addAttribute("totalPage", totalPage);
        model.addAttribute("keyword", keyword);
        model.addAttribute("status", status);
        model.addAttribute("slaFilter", slaFilter);
        model.addAttribute("companyId", companyId);
        model.addAttribute("investigatorId", effectiveInvestigatorId);
        model.addAttribute("incidentType", incidentType);
        model.addAttribute("companies", companyService.findAll());
        model.addAttribute("investigators", staffMemberService.findInvestigators());
        return "case/list";
    }

    @GetMapping("/{id}")
    public String detail(@PathVariable Long id,
                         @AuthenticationPrincipal CustomUserDetails loginUser,
                         Model model) {
        IncidentCaseDTO incidentCase = incidentCaseService.findById(id);
        if (incidentCase == null) {
            return "redirect:/cases";
        }
        InvestigationReportDTO report = reportService.findByCaseIdWithPhotos(id);
        boolean canWriteReport = !"APPROVED".equals(incidentCase.getStatus())
                && (loginUser.isAdmin() || incidentCase.getInvestigatorId().equals(loginUser.getMember().getMemberId()));

        model.addAttribute("incidentCase", incidentCase);
        model.addAttribute("report", report);
        model.addAttribute("canWriteReport", canWriteReport);
        return "case/detail";
    }

    @GetMapping("/{id}/report")
    public String reportForm(@PathVariable Long id,
                             @AuthenticationPrincipal CustomUserDetails loginUser,
                             RedirectAttributes redirectAttributes,
                             Model model) {
        IncidentCaseDTO incidentCase = incidentCaseService.findById(id);
        if (incidentCase == null) {
            return "redirect:/cases";
        }
        if ("APPROVED".equals(incidentCase.getStatus())) {
            redirectAttributes.addFlashAttribute("errorMessage",
                    "承認完了済みの報告書は修正できません / 이미 승인 종결된 보고서는 수정할 수 없습니다");
            return "redirect:/cases/" + id;
        }
        if (!loginUser.isAdmin() && !incidentCase.getInvestigatorId().equals(loginUser.getMember().getMemberId())) {
            redirectAttributes.addFlashAttribute("errorMessage",
                    "担当調査員のみ作成・修正可能です / 배당된 담당 조사관만 작성·수정할 수 있습니다");
            return "redirect:/cases/" + id;
        }

        InvestigationReportDTO report = reportService.findByCaseIdWithPhotos(id);
        if (report == null) {
            report = new InvestigationReportDTO();
            report.setCaseId(id);
            report.setActualVisitDate(LocalDate.now());
            report.setAssessedAmount(incidentCase.getClaimedAmount());
            report.setLiabilityRatio(100);
            report.setDeductibleAmount(incidentCase.getDefaultDeductibleForType());
            report.setApprovedAmount(reportService.calculateApprovedAmount(
                    report.getAssessedAmount(), 100, report.getDeductibleAmount()));
        }

        model.addAttribute("incidentCase", incidentCase);
        model.addAttribute("report", report);
        return "case/report-form";
    }

    @PostMapping("/{id}/report")
    public String saveReport(@PathVariable Long id,
                             @ModelAttribute InvestigationReportDTO report,
                             @RequestParam(defaultValue = "draft") String actionType,
                             @RequestParam(value = "photoFiles", required = false) List<MultipartFile> photoFiles,
                             @RequestParam(value = "photoCategory", required = false) String photoCategory,
                             @RequestParam(value = "photoCaption", required = false) String photoCaption,
                             @AuthenticationPrincipal CustomUserDetails loginUser,
                             RedirectAttributes redirectAttributes,
                             Model model) {
        report.setCaseId(id);
        boolean submitForReview = "submit".equalsIgnoreCase(actionType);
        try {
            reportService.saveOrSubmitReport(
                    report,
                    loginUser.getMember().getMemberId(),
                    loginUser.isAdmin(),
                    submitForReview,
                    photoFiles,
                    photoCategory,
                    photoCaption
            );
            String msg = submitForReview
                    ? "調査報告書を審査待機へ提出しました / 조사보고서를 심사대기 상태로 제출했습니다."
                    : "調査報告書を一時保存しました / 조사보고서를 임시저장(현장조사중)했습니다.";
            redirectAttributes.addFlashAttribute("successMessage", msg);
            return "redirect:/cases/" + id;
        } catch (IllegalArgumentException | IllegalStateException e) {
            IncidentCaseDTO incidentCase = incidentCaseService.findById(id);
            InvestigationReportDTO existing = reportService.findByCaseIdWithPhotos(id);
            if (existing != null) {
                report.setPhotos(existing.getPhotos());
            }
            model.addAttribute("incidentCase", incidentCase);
            model.addAttribute("report", report);
            model.addAttribute("errorMessage", e.getMessage());
            return "case/report-form";
        }
    }

    @PostMapping("/{caseId}/photos/{photoId}/delete")
    public String deletePhoto(@PathVariable Long caseId,
                              @PathVariable Long photoId,
                              @AuthenticationPrincipal CustomUserDetails loginUser,
                              RedirectAttributes redirectAttributes) {
        try {
            reportService.deletePhoto(caseId, photoId, loginUser.getMember().getMemberId(), loginUser.isAdmin());
            redirectAttributes.addFlashAttribute("successMessage", "添付写真を削除しました / 첨부 사진을 삭제했습니다.");
        } catch (IllegalStateException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        return "redirect:/cases/" + caseId + "/report";
    }

    @GetMapping("/{id}/print")
    public String printOfficialReport(@PathVariable Long id, Model model) {
        IncidentCaseDTO incidentCase = incidentCaseService.findById(id);
        if (incidentCase == null) {
            return "redirect:/cases";
        }
        InvestigationReportDTO report = reportService.findByCaseIdWithPhotos(id);
        model.addAttribute("incidentCase", incidentCase);
        model.addAttribute("report", report);
        model.addAttribute("printDate", LocalDate.now());
        return "case/print";
    }
}
