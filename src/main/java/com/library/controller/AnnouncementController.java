/**
 * 作用：公告管理控制器，支持管理员维护公告和读者查看公告。
 */
package com.library.controller;

import com.library.bean.Admin;
import com.library.bean.Announcement;
import com.library.service.AnnouncementService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

@Controller
public class AnnouncementController {

    @Autowired
    private AnnouncementService announcementService;

    @RequestMapping("/admin_announcements.html")
    public ModelAndView adminList() {
        ModelAndView mv = new ModelAndView("admin_announcements");
        mv.addObject("announcements", announcementService.listAll());
        return mv;
    }

    @RequestMapping("/admin_announcement_add.html")
    public ModelAndView addPage() {
        ModelAndView mv = new ModelAndView("admin_announcement_form");
        Announcement announcement = new Announcement();
        announcement.setStatus(AnnouncementService.STATUS_DRAFT);
        announcement.setTargetRoles("ALL");
        mv.addObject("announcement", announcement);
        mv.addObject("formMode", "add");
        return mv;
    }

    @RequestMapping("/admin_announcement_add_do.html")
    public String add(Announcement announcement,
                      @RequestParam(value = "targets", required = false) String[] targets,
                      @RequestParam(value = "action", required = false) String action,
                      HttpSession session,
                      RedirectAttributes ra) {
        Admin admin = (Admin) session.getAttribute("admin");
        if (admin != null) {
            announcement.setPublisherId(admin.getAdminId());
            announcement.setPublisherName(admin.getUsername());
        }
        announcement.setTargetRoles(joinTargets(targets));
        announcement.setStatus(resolveSubmitStatus(action));
        if (announcementService.add(announcement)) {
            ra.addFlashAttribute("succ", AnnouncementService.STATUS_PUBLISHED.equals(announcement.getStatus()) ? "公告发布成功" : "公告已保存为草稿");
        } else {
            ra.addFlashAttribute("error", "公告保存失败");
        }
        return "redirect:/admin_announcements.html";
    }

    @RequestMapping("/admin_announcement_edit.html")
    public ModelAndView editPage(@RequestParam("annId") long annId) {
        ModelAndView mv = new ModelAndView("admin_announcement_form");
        mv.addObject("announcement", announcementService.getById(annId));
        mv.addObject("formMode", "edit");
        return mv;
    }

    @RequestMapping("/admin_announcement_edit_do.html")
    public String edit(Announcement announcement,
                       @RequestParam(value = "targets", required = false) String[] targets,
                       @RequestParam(value = "action", required = false) String action,
                       RedirectAttributes ra) {
        announcement.setTargetRoles(joinTargets(targets));
        announcement.setStatus(resolveSubmitStatus(action));
        if (announcementService.update(announcement)) {
            ra.addFlashAttribute("succ", AnnouncementService.STATUS_PUBLISHED.equals(announcement.getStatus()) ? "公告已发布" : "公告已保存为草稿");
        } else {
            ra.addFlashAttribute("error", "公告更新失败");
        }
        return "redirect:/admin_announcements.html";
    }

    @RequestMapping("/admin_announcement_delete.html")
    public String delete(@RequestParam("annId") long annId, RedirectAttributes ra) {
        if (announcementService.delete(annId)) {
            ra.addFlashAttribute("succ", "公告已删除");
        } else {
            ra.addFlashAttribute("error", "公告删除失败");
        }
        return "redirect:/admin_announcements.html";
    }

    @RequestMapping("/admin_announcement_status.html")
    public String updateStatus(@RequestParam("annId") long annId,
                               @RequestParam("status") String status,
                               RedirectAttributes ra) {
        if (announcementService.updateStatus(annId, status)) {
            ra.addFlashAttribute("succ", "公告状态已更新");
        } else {
            ra.addFlashAttribute("error", "公告状态更新失败");
        }
        return "redirect:/admin_announcements.html";
    }

    @RequestMapping("/reader_announcements.html")
    public ModelAndView readerList(HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_announcements");
        mv.addObject("announcements", announcementService.listPublishedForRole((String) session.getAttribute("roleName")));
        return mv;
    }

    @RequestMapping("/reader_announcement_detail.html")
    public ModelAndView readerDetail(@RequestParam("annId") long annId, HttpSession session, RedirectAttributes ra) {
        Announcement announcement = announcementService.getById(annId);
        String role = announcementService.normalizeTargetRoles((String) announcement.getTargetRoles());
        String userRole = announcementService.normalizeTargetRoles((String) session.getAttribute("roleName"));
        if (!announcementService.isPublished(announcement) || (!"ALL".equals(role) && !role.contains(userRole))) {
            ra.addFlashAttribute("error", "公告不存在或已下线");
            return new ModelAndView("redirect:/reader_announcements.html");
        }
        ModelAndView mv = new ModelAndView("reader_announcement_detail");
        mv.addObject("announcement", announcement);
        return mv;
    }

    private String joinTargets(String[] targets) {
        if (targets == null || targets.length == 0) {
            return "ALL";
        }
        return String.join(",", targets);
    }

    private String resolveSubmitStatus(String action) {
        return "publish".equals(action) ? AnnouncementService.STATUS_PUBLISHED : AnnouncementService.STATUS_DRAFT;
    }
}
