/**
 * 作用：借阅模块控制器，负责借书、还书、借阅记录查询以及借阅数据导出请求。
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.service.BatchDataService;
import com.library.service.BehaviorService;
import com.library.service.BookService;
import com.library.service.LendService;
import com.library.service.SystemLogService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;

@Controller
public class LendController {
    @Autowired
    private LendService lendService;

    @Autowired
    private BookService bookService;

    @Autowired
    private BatchDataService batchDataService;

    @Autowired
    private SystemLogService systemLogService;

    @Autowired
    private BehaviorService behaviorService;

    @RequestMapping("/deletebook.html")
    /**
     * 根据借阅流水号删除借阅记录。
     */
    public String deleteBook(HttpServletRequest request, RedirectAttributes redirectAttributes) {
        long bookId = Long.parseLong(request.getParameter("bookId"));
        if (bookService.deleteBook(bookId)) {
            redirectAttributes.addFlashAttribute("succ", "图书删除成功！");
        } else {
            redirectAttributes.addFlashAttribute("error", "图书删除失败！");
        }
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/lendlist.html")
    /**
     * 加载管理员端全部借阅记录页面。
     */
    public ModelAndView lendList(HttpServletRequest request) {
        ModelAndView modelAndView = new ModelAndView("admin_lend_list");
        modelAndView.addObject("list", lendService.lendList());
        return modelAndView;
    }

    @RequestMapping(value = {"/lend_export.html", "/lend_export"})
    /**
     * 导出借阅记录为CSV文件。
     */
    public void exportLend(HttpServletResponse response) throws IOException {
        String fileName = URLEncoder.encode("lend_records.csv", "UTF-8").replaceAll("\\+", "%20");
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + fileName);
        batchDataService.exportLendCsv(response.getOutputStream());
    }

    @RequestMapping("/mylend.html")
    /**
     * 加载当前读者个人借阅记录页面。
     */
    public ModelAndView myLend(HttpServletRequest request) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            return new ModelAndView("redirect:/login.html");
        }
        ModelAndView modelAndView = new ModelAndView("reader_lend_list");
        modelAndView.addObject("list", lendService.myLendList(readerCard.getReaderId()));
        return modelAndView;
    }

    @RequestMapping("/deletelend.html")
    /**
     * 根据借阅流水号删除指定借阅记录。
     */
    public String deleteLend(HttpServletRequest request, RedirectAttributes redirectAttributes) {
        long serNum = Long.parseLong(request.getParameter("serNum"));
        if (lendService.deleteLend(serNum) > 0) {
            redirectAttributes.addFlashAttribute("succ", "记录删除成功！");
        } else {
            redirectAttributes.addFlashAttribute("error", "记录删除失败！");
        }
        return "redirect:/lendlist.html";
    }

    @RequestMapping("/lendbook.html")
    /**
     * 处理读者借书请求并生成借阅记录。
     */
    public String bookLend(HttpServletRequest request, RedirectAttributes redirectAttributes) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            redirectAttributes.addFlashAttribute("error", "请先登录！");
            return "redirect:/login.html";
        }
        long bookId = Long.parseLong(request.getParameter("bookId"));
        long readerId = readerCard.getReaderId();
        com.library.bean.Book book = bookService.getBook(bookId);
        String bookName = book != null ? book.getName() : "";
        try {
            if (lendService.lendBook(bookId, readerId)) {
                redirectAttributes.addFlashAttribute("succ", "图书借阅成功！");
                behaviorService.record(readerId, bookId, BehaviorService.BORROW, null);
                systemLogService.recordLog("BORROW", "READER", readerId, readerCard.getName(),
                        "借阅图书", "BOOK", bookId,
                        "读者【" + readerCard.getName() + "】借阅《" + bookName + "》", request);
            } else {
                redirectAttributes.addFlashAttribute("error", "图书借阅失败！");
                systemLogService.recordFail("BORROW", "READER", readerId, readerCard.getName(),
                        "借阅图书", "图书借阅失败", request);
            }
        } catch (IllegalStateException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
            systemLogService.recordFail("BORROW", "READER", readerId, readerCard.getName(),
                    "借阅图书", e.getMessage(), request);
        }
        return "redirect:/reader_books.html";
    }

    @RequestMapping("/returnbook.html")
    /**
     * 处理读者还书请求并更新归还状态。
     */
    public String bookReturn(HttpServletRequest request, RedirectAttributes redirectAttributes) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            redirectAttributes.addFlashAttribute("error", "请先登录！");
            return "redirect:/login.html";
        }
        long readerId = readerCard.getReaderId();
        String serNumParam = request.getParameter("serNum");
        String bookIdParam = request.getParameter("bookId");
        Long targetBookId = null;
        boolean ok = false;
        if (serNumParam != null && !serNumParam.trim().isEmpty()) {
            ok = lendService.returnBookBySerNum(Long.parseLong(serNumParam), readerId);
        } else if (bookIdParam != null && !bookIdParam.trim().isEmpty()) {
            targetBookId = Long.parseLong(bookIdParam);
            ok = lendService.returnBook(targetBookId, readerId);
        }
        String bookName = "";
        if (targetBookId != null && bookService.getBook(targetBookId) != null) {
            bookName = bookService.getBook(targetBookId).getName();
        }
        if (ok) {
            redirectAttributes.addFlashAttribute("succ", "图书归还成功！");
            systemLogService.recordLog("RETURN", "READER", readerId, readerCard.getName(),
                    "归还图书", "BOOK", targetBookId,
                    "读者【" + readerCard.getName() + "】归还《" + bookName + "》", request);
        } else {
            redirectAttributes.addFlashAttribute("error", "图书归还失败！");
            systemLogService.recordFail("RETURN", "READER", readerId, readerCard.getName(),
                    "归还图书", "图书归还失败", request);
        }
        return "redirect:/reader_books.html";
    }
}
