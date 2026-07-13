/**
 * 作用：信用分控制器，处理信用分查询和展示
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.service.CreditService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

@Controller
public class CreditController {

    @Autowired
    private CreditService creditService;

    @RequestMapping("/reader_credit.html")
    /**
     * 读者端信用分页面
     */
    public ModelAndView readerCredit(HttpServletRequest request) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            return new ModelAndView("redirect:/login.html");
        }

        long readerId = readerCard.getReaderId();
        Map<String, Object> creditInfo = creditService.getCreditInfo(readerId);

        ModelAndView modelAndView = new ModelAndView("reader_credit");
        modelAndView.addObject("credit", creditInfo);

        // 计算借阅权限和借阅上限
        int creditScore = ((Number) creditInfo.getOrDefault("creditScore", 100)).intValue();
        modelAndView.addObject("minCreditScore", creditService.getMinCreditScore(readerId));
        modelAndView.addObject("finePerDay", creditService.getFinePerDay(readerId));
        modelAndView.addObject("hasPermission", creditScore >= creditService.getMinCreditScore(readerId));
        modelAndView.addObject("isPrivileged", creditScore >= 90);
        modelAndView.addObject("borrowLimit", creditService.getBorrowLimit(readerId));
        modelAndView.addObject("borrowDays", creditService.getBorrowDays(readerId));

        return modelAndView;
    }

    @RequestMapping({"/admin_credit_list.html", "/lib/credit_list.html"})
    /**
     * 管理员端信用分列表页面
     */
    public ModelAndView adminCreditList(
            @RequestParam(value = "level", required = false) String level,
            @RequestParam(value = "readerName", required = false) String readerName,
            HttpServletRequest request) {
        List<Map<String, Object>> credits = creditService.searchCredits(level, readerName);
        ModelAndView modelAndView = new ModelAndView("admin_credit_list");
        modelAndView.addObject("credits", credits);
        modelAndView.addObject("level", level == null ? "" : level);
        modelAndView.addObject("readerName", readerName == null ? "" : readerName);
        String path = request.getRequestURI().substring(request.getContextPath().length());
        modelAndView.addObject("headerType", path.startsWith("/lib/") ? "librarian" : "admin");
        return modelAndView;
    }

    @RequestMapping("/admin_credit_detail.html")
    /**
     * 单个读者信用分详情（ajax 弹窗用，data island 形式返回）
     */
    @org.springframework.web.bind.annotation.ResponseBody
    public Map<String, Object> creditDetail(@RequestParam("readerId") long readerId) {
        Map<String, Object> res = new java.util.HashMap<>();
        Map<String, Object> info = creditService.getCreditInfo(readerId);
        if (info == null) {
            res.put("stateCode", 0);
            res.put("msg", "读者信用分记录不存在");
            return res;
        }
        res.put("stateCode", 1);
        res.put("credit", info);
        res.put("borrowLimit", creditService.getBorrowLimit(readerId));
        res.put("borrowDays", creditService.getBorrowDays(readerId));
        res.put("minCreditScore", creditService.getMinCreditScore(readerId));
        res.put("finePerDay", creditService.getFinePerDay(readerId));
        return res;
    }
}
