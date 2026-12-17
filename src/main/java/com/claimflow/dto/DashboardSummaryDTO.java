package com.claimflow.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

@Getter
@Setter
@ToString
public class DashboardSummaryDTO {
    private int totalCount;
    private int receivedCount;
    private int investigatingCount;
    private int reviewWaitingCount;
    private int underReviewCount;
    private int supplementReqCount;
    private int approvedCount;
    private int dueSoonCount;
    private int overdueCount;

    // Incident Type Distribution for Chart.js
    private int waterLeakCount;
    private int petBiteCount;
    private int mobilityCount;
    private int propertyDamageCount;
    private int fireSmokeCount;
}
