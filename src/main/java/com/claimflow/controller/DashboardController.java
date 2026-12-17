package com.claimflow.controller;

import com.claimflow.dto.DashboardSummaryDTO;
import com.claimflow.dto.IncidentCaseDTO;
import com.claimflow.security.CustomUserDetails;
import com.claimflow.service.IncidentCaseService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;

@Controller
@RequiredArgsConstructor
public class DashboardController {

    private final IncidentCaseService incidentCaseService;

    @GetMapping("/")
    public String dashboard(@AuthenticationPrincipal CustomUserDetails loginUser,
                            @RequestParam(required = false) String scope,
                            Model model) {
        String effectiveScope = scope;
        if (effectiveScope == null || effectiveScope.isBlank()) {
            effectiveScope = loginUser.isAdmin() ? "all" : "mine";
        }
        Long filterInvestigatorId = "mine".equalsIgnoreCase(effectiveScope)
                ? loginUser.getMember().getMemberId()
                : null;

        DashboardSummaryDTO summary = incidentCaseService.getDashboardSummary(filterInvestigatorId);
        List<IncidentCaseDTO> urgentCases = incidentCaseService.findUrgentCases(filterInvestigatorId, 8);

        model.addAttribute("scope", effectiveScope);
        model.addAttribute("summary", summary);
        model.addAttribute("urgentCases", urgentCases);
        return "dashboard/index";
    }
}
