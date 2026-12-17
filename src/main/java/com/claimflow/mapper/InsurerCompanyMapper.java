package com.claimflow.mapper;

import com.claimflow.dto.InsurerCompanyDTO;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface InsurerCompanyMapper {
    List<InsurerCompanyDTO> findAll();
    InsurerCompanyDTO findById(Long companyId);
    int insert(InsurerCompanyDTO company);
    int update(InsurerCompanyDTO company);
    int delete(Long companyId);
    int countCasesByCompanyId(Long companyId);
}
