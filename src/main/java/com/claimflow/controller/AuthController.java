package com.claimflow.controller;

import com.claimflow.dto.StaffMemberDTO;
import com.claimflow.service.StaffMemberService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Map;

@Controller
@RequiredArgsConstructor
@RequestMapping("/members")
public class AuthController {

    private final StaffMemberService staffMemberService;

    @GetMapping("/login")
    public String loginPage() {
        return "member/login";
    }

    @GetMapping("/signup")
    public String signupForm(Model model) {
        model.addAttribute("member", new StaffMemberDTO());
        return "member/signup";
    }

    @PostMapping("/signup")
    public String signup(@ModelAttribute("member") StaffMemberDTO member,
                         Model model,
                         RedirectAttributes redirectAttributes) {
        try {
            staffMemberService.register(member);
            redirectAttributes.addFlashAttribute("successMessage",
                    "調査員アカウント登録が完了しました。ログインしてください。 / 조사관 계정 등록이 완료되었습니다.");
            return "redirect:/members/login";
        } catch (IllegalArgumentException e) {
            model.addAttribute("errorMessage", e.getMessage());
            return "member/signup";
        }
    }

    @GetMapping("/check-id")
    @ResponseBody
    public Map<String, Object> checkUserId(@RequestParam("userId") String userId) {
        boolean available = userId != null && !userId.isBlank() && !staffMemberService.existsByUserId(userId.trim());
        return Map.of("available", available);
    }
}
