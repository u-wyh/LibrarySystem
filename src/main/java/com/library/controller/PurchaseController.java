/**
 * 作用：图书荐购控制器，处理读者荐购提交和管理员荐购审核。
 */
package com.library.controller;

import com.library.bean.Admin;
import com.library.bean.ReaderCard;
import com.library.service.PurchaseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RequestMethod;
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

    @RequestMapping("/reader_purchase.html")
    public ModelAndView readerPurchase(HttpSession session) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            return new ModelAndView("redirect:/login.html");
        }
        ModelAndView mv = new ModelAndView("reader_purchase");
        mv.addObject("suggestions", purchaseService.listByReader(readerCard.getReaderId()));
        return mv;
    }

    @RequestMapping(value = "/reader_purchase_do.html", method = RequestMethod.POST)
    public String submit(@RequestParam("bookName") String bookName,
                         @RequestParam(value = "isbn", required = false) String isbn,
                         @RequestParam(value = "author", required = false) String author,
                         @RequestParam(value = "publisher", required = false) String publisher,
                         @RequestParam(value = "reason", required = false) String reason,
                         HttpSession session,
                         RedirectAttributes ra) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            return "redirect:/login.html";
        }
        if (purchaseService.submit(readerCard.getReaderId(), bookName, isbn, author, publisher, reason)) {
            ra.addFlashAttribute("succ", "荐购申请已提交，等待馆员处理");
        } else {
            ra.addFlashAttribute("error", "提交失败：请至少填写书名，并填写作者或推荐理由");
        }
        return "redirect:/reader_purchase.html";
    }

    @RequestMapping("/admin_suggestions.html")
    public ModelAndView adminSuggestions() {
        ModelAndView mv = new ModelAndView("admin_suggestions");
        mv.addObject("suggestions", purchaseService.listAll());
        mv.addObject("stats", purchaseService.stats());
        return mv;
    }

    @RequestMapping(value = "/admin_suggestion_audit.html", method = RequestMethod.POST)
    public String adminAudit(@RequestParam("suggId") Long suggId,
                             @RequestParam("status") String status,
                             @RequestParam(value = "auditOpinion", required = false) String auditOpinion,
                             HttpSession session,
                             RedirectAttributes ra) {
        String auditorName = "管理员";
        Admin admin = (Admin) session.getAttribute("admin");
        if (admin != null && admin.getUsername() != null) {
            auditorName = admin.getUsername();
        }
        if (purchaseService.audit(suggId, status, auditOpinion, auditorName)) {
            ra.addFlashAttribute("succ", "荐购已处理");
        } else {
            ra.addFlashAttribute("error", "处理失败，请确认状态是否正确");
        }
        return "redirect:/admin_suggestions.html";
    }

    @RequestMapping(value = "/reader_purchase_withdraw.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> withdraw(@RequestParam("suggId") Long suggId, HttpSession session) {
        Map<String, Object> result = new HashMap<>();
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            result.put("success", false); result.put("error", "请先登录"); return result;
        }
        if (purchaseService.withdraw(suggId, readerCard.getReaderId())) {
            result.put("success", true); result.put("message", "已撤回");
        } else {
            result.put("success", false); result.put("error", "撤回失败，仅待审核状态的荐购可以撤回");
        }
        return result;
    }
}
