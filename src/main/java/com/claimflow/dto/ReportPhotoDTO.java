package com.claimflow.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

import java.time.LocalDateTime;

@Getter
@Setter
@ToString
public class ReportPhotoDTO {
    private Long photoId;
    private Long reportId;
    private String photoCategory;
    private String originalName;
    private String savedName;
    private String caption;
    private LocalDateTime createdAt;
}
