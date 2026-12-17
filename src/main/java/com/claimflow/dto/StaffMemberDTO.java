package com.claimflow.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

import java.time.LocalDateTime;

@Getter
@Setter
@ToString
public class StaffMemberDTO {
    private Long memberId;
    private String userId;
    private String password;
    private String name;
    private String nameJa;
    private String branchName;
    private String branchNameJa;
    private String email;
    private String phone;
    private String role;
    private Boolean enabled;
    private LocalDateTime createdAt;

    public String getDisplayName(String lang) {
        if ("ja".equalsIgnoreCase(lang) && nameJa != null && !nameJa.isBlank()) {
            return nameJa;
        }
        return name;
    }

    public String getDisplayBranch(String lang) {
        if ("ja".equalsIgnoreCase(lang) && branchNameJa != null && !branchNameJa.isBlank()) {
            return branchNameJa;
        }
        return branchName;
    }
}
