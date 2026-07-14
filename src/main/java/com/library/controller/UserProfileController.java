/**
 * 作用：管理员端用户兴趣画像控制器。
 */
package com.library.controller;

import com.library.bean.UserProfile;
import com.library.service.BehaviorService;
import com.library.service.UserProfileService;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.annotation.Resource;

@Controller
public class UserProfileController {
    @Resource
    private UserProfileService userProfileService;

    @Resource
    private BehaviorService behaviorService;

    @RequestMapping("/admin_profiles.html")
    public ModelAndView profiles(@RequestParam(value = "readerId", required = false) Long readerId) {
        userProfileService.refreshAll();
        ModelAndView mv = new ModelAndView("admin_profiles");
        mv.addObject("profiles", userProfileService.listAll());
        if (readerId != null) {
            UserProfile profile = userProfileService.getOrRefresh(readerId);
            mv.addObject("selected", profile);
            mv.addObject("readerId", readerId);
            mv.addObject("categoryStats", userProfileService.categoryStats(readerId));
            mv.addObject("authorStats", userProfileService.authorStats(readerId));
            mv.addObject("behaviors", behaviorService.listRecent(readerId, 20));
        }
        return mv;
    }

    @RequestMapping("/admin_profile_refresh.html")
    public String refresh(@RequestParam(value = "readerId", required = false) Long readerId,
                          RedirectAttributes ra) {
        if (readerId == null) {
            userProfileService.refreshAll();
            ra.addFlashAttribute("succ", "已刷新全部用户画像");
            return "redirect:/admin_profiles.html";
        }
        userProfileService.refreshOne(readerId);
        ra.addFlashAttribute("succ", "已刷新读者 " + readerId + " 的画像");
        return "redirect:/admin_profiles.html?readerId=" + readerId;
    }
}
