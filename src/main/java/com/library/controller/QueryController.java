/**
 * 作用：查询中心控制器。3.3 借阅历史多维查询 / 3.4 超期明细 / 3.5 信用扣分明细
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.dao.CreditDao;
import com.library.dao.LendDao;
import com.library.service.CreditService;
import com.library.service.LendService;
import com.library.util.ExcelExportUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Controller
public class QueryController {

    @Autowired
    private LendService lendService;
    @Autowired
    private CreditService creditService;
    @Autowired
    private CreditDao creditDao;
    @Autowired
    private LendDao lendDao;

    /**
     * 历史查询与我的借还功能重复，重定向到 mylend.html
     */
    @RequestMapping("/myLendHistory.html")
    public String myLendHistory() {
        return "redirect:/mylend.html";
    }

    /**
     * 历史查询导出，对应的查询功能已删除，重定向到 mylend.html
     */
    @RequestMapping("/myLendHistoryExport.html")
    public String exportLendHistory() {
        return "redirect:/mylend.html";
    }

    /**
     * 3.4 超期明细。
     */
    @RequestMapping("/reader_overdue_detail.html")
    public ModelAndView overdueDetail(HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_overdue_detail");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        ArrayList<com.library.bean.Lend> overdue = lendService.myOverdue(rc.getReaderId());
        mv.addObject("overdueList", overdue);
        mv.addObject("credit", creditService.getCreditInfo(rc.getReaderId()));
        mv.addObject("borrowDays", creditService.getBorrowDays(rc.getReaderId()));
        mv.addObject("finePerDay", creditService.getFinePerDay(rc.getReaderId()));
        return mv;
    }

    /**
     * 3.5 信用分变动时间线。
     * 因 reader_credit 表本身不存历史，我们直接展示当前 credit 字段及统计；
     * 若有 credit_log 表，优先读取。
     */
    @RequestMapping("/reader_credit_history.html")
    public ModelAndView creditHistory(HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_credit_history");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        Map<String, Object> credit = creditService.getCreditInfo(rc.getReaderId());
        mv.addObject("credit", credit);
        // 暂存于 session 的最近扣分事件（由其他 Controller 在修改时写入）
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> events = (List<Map<String, Object>>) session.getAttribute("creditEvents");
        if (events == null) {
            events = new ArrayList<>();
        }
        mv.addObject("events", events);
        return mv;
    }
}
