package com.claimflow.security;

import com.claimflow.dto.StaffMemberDTO;
import com.claimflow.mapper.StaffMemberMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class CustomUserDetailsService implements UserDetailsService {

    private final StaffMemberMapper staffMemberMapper;

    @Override
    public UserDetails loadUserByUsername(String userId) throws UsernameNotFoundException {
        StaffMemberDTO member = staffMemberMapper.findByUserId(userId);
        if (member == null) {
            throw new UsernameNotFoundException("User not found: " + userId);
        }
        return new CustomUserDetails(member);
    }
}
