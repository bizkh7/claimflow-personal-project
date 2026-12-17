package com.claimflow.mapper;

import com.claimflow.dto.StaffMemberDTO;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface StaffMemberMapper {
    StaffMemberDTO findByUserId(String userId);
    StaffMemberDTO findById(Long memberId);
    List<StaffMemberDTO> findAll();
    List<StaffMemberDTO> findInvestigators();
    int countByUserId(String userId);
    int countByEmail(String email);
    int insert(StaffMemberDTO member);
}
