package com.library.controller;

import com.library.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Map;

@Controller
public class NotificationController {
    @Autowired
    private NotificationService notificationService;

    @RequestMapping("/admin_notifications.html")
    public ModelAndView list() {
        ModelAndView mv = new ModelAndView("admin_notifications");
        mv.addObject("summary", notificationService.summary());
        mv.addObject("notifications", notificationService.listRecent(30));
        return mv;
    }

    @RequestMapping("/admin_notifications_generate.html")
    public String generate(@RequestParam(value = "dueDays", defaultValue = "3") int dueDays, RedirectAttributes ra) {
        Map<String, Object> result = notificationService.generateBorrowReminders(dueDays);
        ra.addFlashAttribute("result", result);
        ra.addFlashAttribute("succ", "到期/逾期提醒生成完成");
        return "redirect:/admin_notifications.html";
    }

    @RequestMapping("/api/notifications/generate")
    @ResponseBody
    public Map<String, Object> generateApi(@RequestParam(value = "dueDays", defaultValue = "3") int dueDays) {
        return notificationService.generateBorrowReminders(dueDays);
    }
}
