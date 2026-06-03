/**
 * 作用：图书荐购控制器。
 * 读者端：/reader_suggest.html, /suggest/add.html
 * 馆员端的荐购审核页面与动作由 LibrarianController 提供（/lib/* 前缀）
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.service.PurchaseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

@Controller
public class PurchaseController {

    @Autowired
    private PurchaseService purchaseService;

    @RequestMapping("/reader_suggest.html")
    public ModelAndView readerSuggestPage(HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_suggest");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        mv.addObject("suggestions", purchaseService.listByReader(rc.getReaderId()));
        return mv;
    }

    @RequestMapping("/suggest/add.html")
    public String addSuggestion(@RequestParam("bookName") String bookName,
                                @RequestParam(value = "isbn", required = false) String isbn,
                                @RequestParam(value = "author", required = false) String author,
                                @RequestParam(value = "reason", required = false) String reason,
                                HttpSession session, RedirectAttributes ra) {
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return "redirect:/login.html";
        }
        if (purchaseService.submit(rc.getReaderId(), bookName, isbn, author, reason)) {
            ra.addFlashAttribute("succ", "荐购已提交，等待馆员审核");
        } else {
            ra.addFlashAttribute("error", "提交失败：书名不能为空");
        }
        return "redirect:/reader_suggest.html";
    }

    // 馆员端的荐购审核页面与动作已迁移到 LibrarianController
    // （类级 @RequestMapping("/lib")），避免重复映射。
}
