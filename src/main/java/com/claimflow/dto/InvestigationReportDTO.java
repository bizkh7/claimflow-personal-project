package com.claimflow.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.ToString;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@ToString
public class InvestigationReportDTO {
    private Long reportId;
    private Long caseId;
    private Long authorId;

    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate actualVisitDate;

    private String causeDetail;
    private String liabilityOpinion;
    private String damageAssessmentDetail;
    private Long assessedAmount;
    private Integer liabilityRatio;
    private Long deductibleAmount;
    private Long approvedAmount;
    private Long reviewerId;
    private String reviewerComment;
    private LocalDateTime submittedAt;
    private LocalDateTime reviewedAt;
    private LocalDateTime updatedAt;

    // Joined Author & Reviewer names
    private String authorName;
    private String authorNameJa;
    private String reviewerName;
    private String reviewerNameJa;

    private List<ReportPhotoDTO> photos = new ArrayList<>();

    public String getDisplayAuthorName(String lang) {
        if ("ja".equalsIgnoreCase(lang) && authorNameJa != null && !authorNameJa.isBlank()) {
            return authorNameJa;
        }
        return authorName;
    }

    public String getDisplayReviewerName(String lang) {
        if ("ja".equalsIgnoreCase(lang) && reviewerNameJa != null && !reviewerNameJa.isBlank()) {
            return reviewerNameJa;
        }
        return reviewerName;
    }
}
