package com.claimflow.service;

import com.claimflow.dto.InsurerCompanyDTO;
import com.claimflow.mapper.InsurerCompanyMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class InsurerCompanyService {

    private final InsurerCompanyMapper insurerCompanyMapper;

    public List<InsurerCompanyDTO> findAll() {
        return insurerCompanyMapper.findAll();
    }

    public InsurerCompanyDTO findById(Long companyId) {
        return insurerCompanyMapper.findById(companyId);
    }

    @Transactional
    public void register(InsurerCompanyDTO company) {
        normalizeDefaults(company);
        insurerCompanyMapper.insert(company);
    }

    @Transactional
    public void update(InsurerCompanyDTO company) {
        normalizeDefaults(company);
        insurerCompanyMapper.update(company);
    }

    @Transactional
    public void delete(Long companyId) {
        int caseCount = insurerCompanyMapper.countCasesByCompanyId(companyId);
        if (caseCount > 0) {
            throw new IllegalStateException("배당된 사건(" + caseCount + "건)이 존재하는 원수보험사는 삭제할 수 없습니다 / 割当案件が存在する保険会社は削除できません");
        }
        insurerCompanyMapper.delete(companyId);
    }

    private void normalizeDefaults(InsurerCompanyDTO company) {
        if (company.getGeneralDeductible() == null || company.getGeneralDeductible() < 0) {
            company.setGeneralDeductible(200000L);
        }
        if (company.getLeakDeductible() == null || company.getLeakDeductible() < 0) {
            company.setLeakDeductible(500000L);
        }
        if (company.getSlaDays() == null || company.getSlaDays() < 1) {
            company.setSlaDays(14);
        }
        if (company.getNameJa() == null || company.getNameJa().isBlank()) {
            company.setNameJa(company.getName());
        }
        if (company.getContactDeptJa() == null || company.getContactDeptJa().isBlank()) {
            company.setContactDeptJa(company.getContactDept());
        }
    }
}
