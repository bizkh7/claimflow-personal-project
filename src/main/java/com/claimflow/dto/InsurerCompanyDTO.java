package com.claimflow.dto;

import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

import java.time.LocalDateTime;

@Getter
@Setter
@ToString
public class InsurerCompanyDTO {
    private Long companyId;
    private String companyCode;
    private String name;
    private String nameJa;
    private Long generalDeductible;
    private Long leakDeductible;
    private String contactDept;
    private String contactDeptJa;
    private String contactPhone;
    private Integer slaDays;
    private LocalDateTime createdAt;
    private Integer caseCount;

    public String getDisplayName(String lang) {
        if ("ja".equalsIgnoreCase(lang) && nameJa != null && !nameJa.isBlank()) {
            return nameJa;
        }
        return name;
    }

    public String getDisplayDept(String lang) {
        if ("ja".equalsIgnoreCase(lang) && contactDeptJa != null && !contactDeptJa.isBlank()) {
            return contactDeptJa;
        }
        return contactDept;
    }
}
