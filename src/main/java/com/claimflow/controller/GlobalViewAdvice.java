package com.claimflow.controller;

import com.claimflow.security.CustomUserDetails;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.ui.Model;

import java.util.Locale;

@ControllerAdvice
public class GlobalViewAdvice {

    @ModelAttribute
    public void addGlobalAttributes(@AuthenticationPrincipal CustomUserDetails loginUser,
                                    HttpServletRequest request,
                                    Model model) {
        Locale locale = LocaleContextHolder.getLocale();
        String lang = (locale != null && "ko".equalsIgnoreCase(locale.getLanguage())) ? "ko" : "ja";
        model.addAttribute("lang", lang);
        model.addAttribute("currentUri", request.getRequestURI());

        if (loginUser != null) {
            model.addAttribute("currentMember", loginUser.getMember());
            model.addAttribute("isAdmin", loginUser.isAdmin());
        } else {
            model.addAttribute("isAdmin", false);
        }
    }
}
