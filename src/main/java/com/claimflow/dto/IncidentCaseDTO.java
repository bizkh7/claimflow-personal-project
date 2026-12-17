package com.claimflow.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.ToString;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

@Getter
@Setter
@ToString
public class IncidentCaseDTO {
    private Long caseId;
    private String caseNumber;
    private Long companyId;
    private Long investigatorId;
    private String incidentType;
    private String policyNumber;
    private String insuredName;
    private String victimName;
    private String victimPhone;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate incidentDate;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate dueDate;

    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private LocalDateTime visitStart;

    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private LocalDateTime visitEnd;

    private String location;
    private String locationJa;
    private Long claimedAmount;
    private String summary;
    private String summaryJa;
    private String status;
    private LocalDateTime createdAt;

    // Joined Metadata
    private String companyCode;
    private String companyName;
    private String companyNameJa;
    private Long generalDeductible;
    private Long leakDeductible;
    private String investigatorName;
    private String investigatorNameJa;
    private String investigatorBranch;
    private String investigatorBranchJa;
    private Long reportId;
    private Long approvedAmount;

    public String getDisplayCompanyName(String lang) {
        if ("ja".equalsIgnoreCase(lang) && companyNameJa != null && !companyNameJa.isBlank()) {
            return companyNameJa;
        }
        return companyName;
    }

    public String getDisplayInvestigatorName(String lang) {
        if ("ja".equalsIgnoreCase(lang) && investigatorNameJa != null && !investigatorNameJa.isBlank()) {
            return investigatorNameJa;
        }
        return investigatorName;
    }

    public String getDisplayLocation(String lang) {
        if ("ja".equalsIgnoreCase(lang) && locationJa != null && !locationJa.isBlank()) {
            return locationJa;
        }
        return location;
    }

    public String getDisplaySummary(String lang) {
        if ("ja".equalsIgnoreCase(lang) && summaryJa != null && !summaryJa.isBlank()) {
            return summaryJa;
        }
        return summary;
    }

    public long getDaysRemaining() {
        if (dueDate == null) {
            return 99L;
        }
        return ChronoUnit.DAYS.between(LocalDate.now(), dueDate);
    }

    /**
     * SLA 기한 판정:
     * - COMPLETED : 심사승인 종결
     * - OVERDUE   : 미종결 상태에서 제출마감일 경과 (기한 만료)
     * - DUE_SOON  : 미종결 상태에서 제출마감일 D-3 ~ D-Day (제출 임박)
     * - ON_TRACK  : 기한 여유
     */
    public String getSlaState() {
        if ("APPROVED".equals(status)) {
            return "COMPLETED";
        }
        long diff = getDaysRemaining();
        if (diff < 0) {
            return "OVERDUE";
        }
        if (diff <= 3) {
            return "DUE_SOON";
        }
        return "ON_TRACK";
    }

    public String getDdayLabel() {
        if ("APPROVED".equals(status)) {
            return "DONE";
        }
        long diff = getDaysRemaining();
        if (diff < 0) {
            return "D+" + Math.abs(diff);
        }
        if (diff == 0) {
            return "D-Day";
        }
        return "D-" + diff;
    }

    public Long getDefaultDeductibleForType() {
        if ("WATER_LEAK".equals(incidentType)) {
            return leakDeductible != null ? leakDeductible : 500000L;
        }
        return generalDeductible != null ? generalDeductible : 200000L;
    }
}
