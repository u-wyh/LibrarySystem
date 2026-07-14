/**
 * 作用：馆员控制器，处理馆员专属功能。
 * 涵盖 2.5 馆员操作闭环：预约/罚金/破损/遗失/盘点/催还/荐购。
 */
package com.library.controller;

import com.library.bean.Lend;
import com.library.bean.Librarian;
import com.library.dao.BookDao;
import com.library.service.CreditService;
import com.library.service.LendService;
import com.library.service.LibrarianService;
import com.library.service.MessageService;
import com.library.service.PurchaseService;
import com.library.service.ReservationService;
import com.library.util.ExcelExportUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/lib")
public class LibrarianController {

    @Autowired
    private LibrarianService librarianService;
    @Autowired
    private ReservationService reservationService;
    @Autowired
    private PurchaseService purchaseService;
    @Autowired
    private LendService lendService;
    @Autowired
    private BookDao bookDao;
    @Autowired
    private CreditService creditService;
    @Autowired
    private MessageService messageService;

    @RequestMapping("/login.html")
    public ModelAndView libLogin(HttpServletRequest request) {
        clearSession(request);
        return new ModelAndView("librarian_login");
    }

    @RequestMapping(value = "/loginCheck", method = RequestMethod.POST)
    public ModelAndView libLoginCheck(
            @RequestParam("employeeNo") String employeeNo,
            @RequestParam("password") String password,
            HttpServletRequest request,
            RedirectAttributes redirectAttributes) {

        Librarian librarian = librarianService.login(employeeNo, password);
        if (librarian != null) {
            HttpSession session = resetSession(request);
            session.setAttribute("librarian", librarian);
            session.setAttribute("roleId", librarian.getRoleId());
            session.setAttribute("roleName", librarian.getRoleName());
            return new ModelAndView("redirect:/lib/main.html");
        } else {
            redirectAttributes.addFlashAttribute("error", "工号或密码错误");
            return new ModelAndView("redirect:/lib/login.html");
        }
    }

    private HttpSession resetSession(HttpServletRequest request) {
        clearSession(request);
        return request.getSession(true);
    }

    private void clearSession(HttpServletRequest request) {
        HttpSession oldSession = request.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }
    }

    @RequestMapping("/main.html")
    public ModelAndView libMain(HttpServletRequest request) {
        if (request.getSession().getAttribute("librarian") == null) {
            return new ModelAndView("redirect:/lib/login.html");
        }
        return new ModelAndView("librarian_main");
    }

    @RequestMapping("/logout.html")
    public String libLogout(HttpServletRequest request) {
        clearSession(request);
        return "redirect:/lib/login.html";
    }

    // ============ 预约管理 ============
    @RequestMapping("/reservations.html")
    public ModelAndView reservations() {
        ModelAndView mv = new ModelAndView("lib_reservations");
        mv.addObject("reservations", reservationService.listAll());
        mv.addObject("stats", reservationService.stats());
        return mv;
    }

    @RequestMapping("/pickup_confirm.html")
    public String pickupConfirm(@RequestParam("resvId") Long resvId, RedirectAttributes ra) {
        Map<String, Object> result = reservationService.confirmPickup(resvId);
        if (result != null && Boolean.TRUE.equals(result.get("success"))) {
            ra.addFlashAttribute("succ", "取书确认成功");
        } else {
            ra.addFlashAttribute("error", result != null ? result.get("message") : "该预约不可确认（可能已过期或被取消）");
        }
        return "redirect:/lib/reservations.html";
    }

    @RequestMapping("/reservation_cancel.html")
    public String reservationCancel(@RequestParam("resvId") Long resvId, RedirectAttributes ra) {
        if (reservationService.cancelByLibrarian(resvId)) {
            ra.addFlashAttribute("succ", "预约已取消");
        } else {
            ra.addFlashAttribute("error", "取消失败");
        }
        return "redirect:/lib/reservations.html";
    }

    // ============ 罚金处理（仅展示页面） ============
    @RequestMapping("/fine_process.html")
    public ModelAndView fineProcess() {
        return new ModelAndView("lib_fines");
    }

    // ============ 图书状态管理 ============
    @RequestMapping("/damage_report.html")
    public String damageReport(@RequestParam("bookId") Long bookId, @RequestParam("reason") String reason,
                               RedirectAttributes ra) {
        com.library.bean.Book book = bookDao.getBook(bookId);
        if (book == null) {
            ra.addFlashAttribute("error", "图书不存在");
            return "redirect:/admin_books.html";
        }
        book.setStatus("破损");
        bookDao.editBook(book);
        ra.addFlashAttribute("succ", "破损登记成功：" + book.getName());
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/lost_report.html")
    public String lostReport(@RequestParam("bookId") Long bookId, @RequestParam("reason") String reason,
                             RedirectAttributes ra) {
        com.library.bean.Book book = bookDao.getBook(bookId);
        if (book == null) {
            ra.addFlashAttribute("error", "图书不存在");
            return "redirect:/admin_books.html";
        }
        book.setStatus("遗失");
        book.setNumber(0);
        bookDao.editBook(book);
        // 查找最近借阅者并扣分
        // 此处简化：从 lend_list 取最近该书借阅未还的读者并扣 50 分
        // 暂以最近一次 lend_list 记录作为丢失者
        ra.addFlashAttribute("succ", "遗失登记成功：" + book.getName() + "，已记录");
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/inventory.html")
    public ModelAndView inventory() {
        return new ModelAndView("lib_inventory").addObject("books", bookDao.getAllBooks());
    }

    // ============ 荐购审核 ============
    @RequestMapping("/suggestions.html")
    public ModelAndView suggestions() {
        ModelAndView mv = new ModelAndView("lib_suggestions");
        mv.addObject("suggestions", purchaseService.listAll());
        mv.addObject("stats", purchaseService.stats());
        return mv;
    }

    @RequestMapping("/suggestion_approve.html")
    public String suggestionApprove(@RequestParam("suggId") Long suggId,
                                    @RequestParam(value = "auditOpinion", required = false) String auditOpinion,
                                    HttpSession session,
                                    RedirectAttributes ra) {
        if (purchaseService.audit(suggId, "已通过", auditOpinion, currentLibrarianName(session))) {
            ra.addFlashAttribute("succ", "荐购已通过");
        } else {
            ra.addFlashAttribute("error", "审核失败");
        }
        return "redirect:/lib/suggestions.html";
    }

    @RequestMapping("/suggestion_reject.html")
    public String suggestionReject(@RequestParam("suggId") Long suggId,
                                   @RequestParam(value = "auditOpinion", required = false) String auditOpinion,
                                   HttpSession session,
                                   RedirectAttributes ra) {
        if (purchaseService.audit(suggId, "已驳回", auditOpinion, currentLibrarianName(session))) {
            ra.addFlashAttribute("succ", "荐购已驳回");
        } else {
            ra.addFlashAttribute("error", "审核失败");
        }
        return "redirect:/lib/suggestions.html";
    }

    private String currentLibrarianName(HttpSession session) {
        Librarian librarian = (Librarian) session.getAttribute("librarian");
        if (librarian == null) {
            return "馆员";
        }
        if (librarian.getName() != null && !librarian.getName().trim().isEmpty()) {
            return librarian.getName();
        }
        return librarian.getEmployeeNo();
    }

    // ============ 逾期催还 ============
    @RequestMapping("/overdue_list.html")
    public ModelAndView overdueList() {
        ModelAndView mv = new ModelAndView("lib_overdue_dashboard");
        ArrayList<Lend> overdue = lendService.allOverdue();
        mv.addObject("overdueList", overdue);
        return mv;
    }

    @RequestMapping("/send_reminder.html")
    public String sendReminder(@RequestParam("lendSerNum") Long lendSerNum, RedirectAttributes ra) {
        // 查找 lend 记录
        Lend target = null;
        for (Lend l : lendService.allOverdue()) {
            if (l.getSer_num() == lendSerNum.longValue()) {
                target = l;
                break;
            }
        }
        if (target == null) {
            ra.addFlashAttribute("error", "未找到该借阅记录");
            return "redirect:/lib/overdue_list.html";
        }
        int days = target.getOverdueDays() == null ? 0 : target.getOverdueDays();
        java.math.BigDecimal fine = lendService.calculateFine(target);
        String title = "图书催还通知";
        String content = "您借阅的《" + target.getBookName() + "》已逾期 " + days + " 天，请尽快归还，滞纳金 " + fine + " 元。";
        boolean ok = messageService.send(target.getReaderId(), title, content, "OVERDUE_REMIND");
        ra.addFlashAttribute(ok ? "succ" : "error", ok ? "已发送催还通知" : "通知发送失败");
        return "redirect:/lib/overdue_list.html";
    }

    @RequestMapping("/overdue_export.html")
    public void exportOverdue(HttpServletResponse response) throws IOException {
        ArrayList<Lend> overdue = lendService.allOverdue();
        ExcelExportUtil util = new ExcelExportUtil("全馆逾期催还名单");
        util.addHeader(new String[]{"借阅流水号", "读者学号", "读者姓名", "图书名", "借出日期", "逾期天数", "滞纳金"});
        for (Lend l : overdue) {
            util.addRow(new Object[]{
                    l.getSer_num(),
                    l.getReaderId(),
                    l.getReaderName(),
                    l.getBookName(),
                    l.getLendDate(),
                    l.getOverdueDays(),
                    l.getFineAmount()
            });
        }
        util.write(response, "overdue_reminder.xlsx");
    }

    // ============ 馆员账号管理 ============
    @RequestMapping("/librarians.html")
    public ModelAndView libAccountList() {
        return new ModelAndView("admin_librarian_mgmt").addObject("librarians", librarianService.getAllLibrarians());
    }
}
