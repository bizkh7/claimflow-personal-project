package com.claimflow.controller.admin;

import com.claimflow.dto.IncidentCaseDTO;
import com.claimflow.dto.InsurerCompanyDTO;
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
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;

@Controller
@RequiredArgsConstructor
@RequestMapping("/admin")
public class AdminManagementController {

    private final IncidentCaseService incidentCaseService;
    private final InvestigationReportService reportService;
    private final InsurerCompanyService companyService;
    private final StaffMemberService staffMemberService;

    @GetMapping("/cases/new")
    public String newCaseForm(Model model) {
        IncidentCaseDTO incidentCase = new IncidentCaseDTO();
        incidentCase.setIncidentDate(LocalDate.now().minusDays(1));
        incidentCase.setDueDate(LocalDate.now().plusDays(14));
        incidentCase.setIncidentType("WATER_LEAK");
        model.addAttribute("incidentCase", incidentCase);
        model.addAttribute("editMode", false);
        populateCaseFormLookups(model);
        return "admin/case-form";
    }

    @PostMapping("/cases")
    public String createCase(@ModelAttribute("incidentCase") IncidentCaseDTO incidentCase,
                             RedirectAttributes redirectAttributes,
                             Model model) {
        try {
            Long caseId = incidentCaseService.registerCase(incidentCase);
            redirectAttributes.addFlashAttribute("successMessage",
                    "新規事故案件を受付・割当しました (" + incidentCase.getCaseNumber() + ") / 신규 사건 접수 및 배당이 완료되었습니다.");
            return "redirect:/cases/" + caseId;
        } catch (IllegalArgumentException | IllegalStateException e) {
            model.addAttribute("editMode", false);
            model.addAttribute("errorMessage", e.getMessage());
            populateCaseFormLookups(model);
            return "admin/case-form";
        }
    }

    @GetMapping("/cases/{id}/edit")
    public String editCaseForm(@PathVariable Long id,
                               RedirectAttributes redirectAttributes,
                               Model model) {
        IncidentCaseDTO incidentCase = incidentCaseService.findById(id);
        if (incidentCase == null) {
            return "redirect:/cases";
        }
        if ("APPROVED".equals(incidentCase.getStatus())) {
            redirectAttributes.addFlashAttribute("errorMessage",
                    "承認完了済みの案件は編集できません / 승인 종결된 사건은 수정할 수 없습니다.");
            return "redirect:/cases/" + id;
        }
        model.addAttribute("incidentCase", incidentCase);
        model.addAttribute("editMode", true);
        populateCaseFormLookups(model);
        return "admin/case-form";
    }

    @PostMapping("/cases/{id}/update")
    public String updateCase(@PathVariable Long id,
                             @ModelAttribute("incidentCase") IncidentCaseDTO incidentCase,
                             RedirectAttributes redirectAttributes,
                             Model model) {
        incidentCase.setCaseId(id);
        try {
            incidentCaseService.updateCase(incidentCase);
            redirectAttributes.addFlashAttribute("successMessage",
                    "案件情報・訪問日程を更新しました / 사건 정보 및 조사 일정을 수정했습니다.");
            return "redirect:/cases/" + id;
        } catch (IllegalArgumentException | IllegalStateException e) {
            model.addAttribute("editMode", true);
            model.addAttribute("errorMessage", e.getMessage());
            populateCaseFormLookups(model);
            return "admin/case-form";
        }
    }

    @PostMapping("/cases/{id}/delete")
    public String deleteCase(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            incidentCaseService.deleteCase(id);
            redirectAttributes.addFlashAttribute("successMessage",
                    "案件を削除しました / 사건을 삭제했습니다.");
            return "redirect:/cases";
        } catch (IllegalStateException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
            return "redirect:/cases/" + id;
        }
    }

    @PostMapping("/cases/{id}/review-start")
    public String startReview(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            reportService.startReview(id);
            redirectAttributes.addFlashAttribute("successMessage",
                    "ステータスを「審査中」に変更しました / 사건 상태를 [심사중]으로 전환했습니다.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        return "redirect:/cases/" + id;
    }

    @PostMapping("/cases/{id}/approve")
    public String approveCase(@PathVariable Long id,
                              @RequestParam(required = false) String reviewerComment,
                              @AuthenticationPrincipal CustomUserDetails loginUser,
                              RedirectAttributes redirectAttributes) {
        try {
            reportService.approveReport(id, loginUser.getMember().getMemberId(), reviewerComment);
            redirectAttributes.addFlashAttribute("successMessage",
                    "損害査定報告書を最終承認・終結しました / 조사보고서를 최종 승인·종결 처리했습니다.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        return "redirect:/cases/" + id;
    }

    @PostMapping("/cases/{id}/supplement")
    public String requestSupplement(@PathVariable Long id,
                                    @RequestParam String reviewerComment,
                                    @AuthenticationPrincipal CustomUserDetails loginUser,
                                    RedirectAttributes redirectAttributes) {
        try {
            reportService.requestSupplement(id, loginUser.getMember().getMemberId(), reviewerComment);
            redirectAttributes.addFlashAttribute("errorMessage",
                    "担当調査員へ補完要請（差戻し）を送信しました / 담당 조사관에게 보완요청(반려) 처리했습니다.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        return "redirect:/cases/" + id;
    }

    @GetMapping("/companies")
    public String companyList(@RequestParam(required = false) Long editId, Model model) {
        model.addAttribute("companies", companyService.findAll());
        if (editId != null) {
            InsurerCompanyDTO target = companyService.findById(editId);
            model.addAttribute("companyForm", target != null ? target : new InsurerCompanyDTO());
            model.addAttribute("editMode", target != null);
        } else {
            InsurerCompanyDTO blank = new InsurerCompanyDTO();
            blank.setGeneralDeductible(200000L);
            blank.setLeakDeductible(500000L);
            blank.setSlaDays(14);
            model.addAttribute("companyForm", blank);
            model.addAttribute("editMode", false);
        }
        return "admin/companies";
    }

    @PostMapping("/companies")
    public String createCompany(@ModelAttribute InsurerCompanyDTO company,
                                RedirectAttributes redirectAttributes) {
        companyService.register(company);
        redirectAttributes.addFlashAttribute("successMessage",
                "委託保険会社を登録しました / 위탁 원수보험사를 등록했습니다.");
        return "redirect:/admin/companies";
    }

    @PostMapping("/companies/{id}/update")
    public String updateCompany(@PathVariable Long id,
                                @ModelAttribute InsurerCompanyDTO company,
                                RedirectAttributes redirectAttributes) {
        company.setCompanyId(id);
        companyService.update(company);
        redirectAttributes.addFlashAttribute("successMessage",
                "委託保険会社情報を更新しました / 원수보험사 정보를 수정했습니다.");
        return "redirect:/admin/companies";
    }

    @PostMapping("/companies/{id}/delete")
    public String deleteCompany(@PathVariable Long id, RedirectAttributes redirectAttributes) {
        try {
            companyService.delete(id);
            redirectAttributes.addFlashAttribute("successMessage",
                    "委託保険会社を削除しました / 원수보험사를 삭제했습니다.");
        } catch (IllegalStateException e) {
            redirectAttributes.addFlashAttribute("errorMessage", e.getMessage());
        }
        return "redirect:/admin/companies";
    }

    private void populateCaseFormLookups(Model model) {
        model.addAttribute("companies", companyService.findAll());
        model.addAttribute("investigators", staffMemberService.findInvestigators());
        model.addAttribute("recentScheduledCases", incidentCaseService.findCasesPage(null, null, null, null, null, null, 1, 8));
    }
}
