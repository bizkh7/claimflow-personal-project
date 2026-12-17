package com.claimflow.service;

import com.claimflow.dto.StaffMemberDTO;
import com.claimflow.mapper.StaffMemberMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class StaffMemberService {

    private final StaffMemberMapper staffMemberMapper;
    private final PasswordEncoder passwordEncoder;

    public StaffMemberDTO findByUserId(String userId) {
        return staffMemberMapper.findByUserId(userId);
    }

    public StaffMemberDTO findById(Long memberId) {
        return staffMemberMapper.findById(memberId);
    }

    public List<StaffMemberDTO> findAll() {
        return staffMemberMapper.findAll();
    }

    public List<StaffMemberDTO> findInvestigators() {
        return staffMemberMapper.findInvestigators();
    }

    public boolean existsByUserId(String userId) {
        return staffMemberMapper.countByUserId(userId) > 0;
    }

    @Transactional
    public void register(StaffMemberDTO member) {
        if (member.getUserId() == null || member.getUserId().isBlank()) {
            throw new IllegalArgumentException("사번(아이디)을 입력하세요 / 社員IDを入力してください");
        }
        if (member.getPassword() == null || member.getPassword().length() < 4) {
            throw new IllegalArgumentException("비밀번호는 4자 이상 입력하세요 / パスワードは4文字以上入力してください");
        }
        if (existsByUserId(member.getUserId().trim())) {
            throw new IllegalArgumentException("이미 등록된 사번(아이디)입니다 / 既に使用されている社員IDです");
        }
        if (staffMemberMapper.countByEmail(member.getEmail()) > 0) {
            throw new IllegalArgumentException("이미 등록된 이메일입니다 / 既に登録されているメールアドレスです");
        }
        member.setUserId(member.getUserId().trim());
        member.setPassword(passwordEncoder.encode(member.getPassword()));
        if (member.getBranchName() == null || member.getBranchName().isBlank()) {
            member.setBranchName("수도권 일상배상1팀");
        }
        if (member.getBranchNameJa() == null || member.getBranchNameJa().isBlank()) {
            member.setBranchNameJa(member.getBranchName());
        }
        if (member.getNameJa() == null || member.getNameJa().isBlank()) {
            member.setNameJa(member.getName());
        }
        member.setRole("USER");
        staffMemberMapper.insert(member);
    }
}
