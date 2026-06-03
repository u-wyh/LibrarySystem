/**
 * 作用：馆员控制器，处理馆员专属功能
 */
package com.library.controller;

import com.library.bean.Librarian;
import com.library.service.LibrarianService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import java.util.List;

@Controller
@RequestMapping("/lib")
public class LibrarianController {

    @Autowired
    private LibrarianService librarianService;

    @RequestMapping("/login.html")
    /**
     * 馆员登录页面
     */
    public ModelAndView libLogin() {
        return new ModelAndView("librarian_login");
    }

    @RequestMapping("/loginCheck")
    /**
     * 馆员登录验证
     */
    public ModelAndView libLoginCheck(
            @RequestParam("employeeNo") String employeeNo,
            @RequestParam("password") String password,
            HttpServletRequest request,
            RedirectAttributes redirectAttributes) {

        Librarian librarian = librarianService.login(employeeNo, password);
        if (librarian != null) {
            request.getSession().setAttribute("librarian", librarian);
            request.getSession().setAttribute("roleId", librarian.getRoleId());
            request.getSession().setAttribute("roleName", librarian.getRoleName());
            return new ModelAndView("redirect:/lib/main.html");
        } else {
            redirectAttributes.addFlashAttribute("error", "工号或密码错误");
            return new ModelAndView("redirect:/lib/login.html");
        }
    }

    @RequestMapping("/main.html")
    /**
     * 馆员主页
     */
    public ModelAndView libMain(HttpServletRequest request) {
        Librarian librarian = (Librarian) request.getSession().getAttribute("librarian");
        if (librarian == null) {
            return new ModelAndView("redirect:/lib/login.html");
        }
        return new ModelAndView("librarian_main");
    }

    @RequestMapping("/logout.html")
    /**
     * 馆员退出登录
     */
    public String libLogout(HttpServletRequest request) {
        request.getSession().invalidate();
        return "redirect:/lib/login.html";
    }

    // ============ 读者信用分管理 ============
    @RequestMapping("/credit_list.html")
    /**
     * 馆员端信用分列表页面
     */
    public ModelAndView creditList() {
        return new ModelAndView("lib_credit_list").addObject("credits", librarianService.getAllLibrarians());
    }

    // ============ 预约管理 ============
    @RequestMapping("/reservations.html")
    /**
     * 预约审核列表
     */
    public ModelAndView reservations() {
        return new ModelAndView("lib_reservations");
    }

    @RequestMapping("/pickup_confirm.html")
    /**
     * 确认到馆取书
     */
    public String pickupConfirm(@RequestParam("resvId") Long resvId, RedirectAttributes redirectAttributes) {
        // TODO: 实现确认取书逻辑
        redirectAttributes.addFlashAttribute("succ", "取书确认成功");
        return "redirect:/lib/reservations.html";
    }

    @RequestMapping("/reservation_cancel.html")
    /**
     * 取消预约
     */
    public String reservationCancel(@RequestParam("resvId") Long resvId, RedirectAttributes redirectAttributes) {
        // TODO: 实现取消预约逻辑
        redirectAttributes.addFlashAttribute("succ", "预约已取消");
        return "redirect:/lib/reservations.html";
    }

    // ============ 罚金处理 ============
    @RequestMapping("/fine_process.html")
    /**
     * 罚金处理页面
     */
    public ModelAndView fineProcess() {
        return new ModelAndView("lib_fines");
    }

    // ============ 图书状态管理 ============
    @RequestMapping("/damage_report.html")
    /**
     * 破损登记
     */
    public String damageReport(
            @RequestParam("bookId") Long bookId,
            @RequestParam("reason") String reason,
            RedirectAttributes redirectAttributes) {
        // TODO: 实现破损登记逻辑，更新图书状态为"破损"
        redirectAttributes.addFlashAttribute("succ", "破损登记成功");
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/lost_report.html")
    /**
     * 遗失登记
     */
    public String lostReport(
            @RequestParam("bookId") Long bookId,
            @RequestParam("reason") String reason,
            RedirectAttributes redirectAttributes) {
        // TODO: 实现遗失登记逻辑，更新图书状态为"遗失"，触发赔偿流程
        redirectAttributes.addFlashAttribute("succ", "遗失登记成功");
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/inventory.html")
    /**
     * 图书盘点
     */
    public ModelAndView inventory() {
        return new ModelAndView("lib_inventory");
    }

    // ============ 荐购审核 ============
    @RequestMapping("/suggestions.html")
    /**
     * 荐购审核列表
     */
    public ModelAndView suggestions() {
        return new ModelAndView("lib_suggestions");
    }

    @RequestMapping("/suggestion_approve.html")
    /**
     * 审核通过荐购
     */
    public String suggestionApprove(@RequestParam("suggId") Long suggId, RedirectAttributes redirectAttributes) {
        // TODO: 实现荐购审核通过逻辑
        redirectAttributes.addFlashAttribute("succ", "荐购已通过");
        return "redirect:/lib/suggestions.html";
    }

    @RequestMapping("/suggestion_reject.html")
    /**
     * 驳回荐购
     */
    public String suggestionReject(
            @RequestParam("suggId") Long suggId,
            @RequestParam("opinion") String opinion,
            RedirectAttributes redirectAttributes) {
        // TODO: 实现荐购驳回逻辑
        redirectAttributes.addFlashAttribute("succ", "荐购已驳回");
        return "redirect:/lib/suggestions.html";
    }

    // ============ 逾期催还 ============
    @RequestMapping("/overdue_list.html")
    /**
     * 逾期列表
     */
    public ModelAndView overdueList() {
        return new ModelAndView("lib_overdue_dashboard");
    }

    @RequestMapping("/send_reminder.html")
    /**
     * 发送催还通知
     */
    public String sendReminder(@RequestParam("lendSerNum") Long lendSerNum, RedirectAttributes redirectAttributes) {
        // TODO: 实现发送催还通知逻辑
        redirectAttributes.addFlashAttribute("succ", "催还通知已发送");
        return "redirect:/lib/overdue_list.html";
    }
}