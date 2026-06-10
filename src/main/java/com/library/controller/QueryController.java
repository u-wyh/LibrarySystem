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
     * 3.3 借阅历史多维查询。
     */
    @RequestMapping("/myLendHistory.html")
    public ModelAndView myLendHistory(@RequestParam(value = "keyword", required = false) String keyword,
                                      @RequestParam(value = "startDate", required = false) String startDate,
                                      @RequestParam(value = "endDate", required = false) String endDate,
                                      @RequestParam(value = "status", required = false) String status,
                                      HttpSession session) {
        ModelAndView mv = new ModelAndView("myLendHistory");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        ArrayList<com.library.bean.Lend> lends = lendService.searchMyLend(rc.getReaderId(), keyword, startDate, endDate, status);
        mv.addObject("lends", lends);
        mv.addObject("keyword", keyword == null ? "" : keyword);
        mv.addObject("startDate", startDate == null ? "" : startDate);
        mv.addObject("endDate", endDate == null ? "" : endDate);
        mv.addObject("status", status == null ? "all" : status);
        mv.addObject("nowMillis", System.currentTimeMillis());
        return mv;
    }

    /**
     * 3.3 导出借阅历史。
     */
    @RequestMapping("/myLendHistoryExport.html")
    public void exportLendHistory(@RequestParam(value = "keyword", required = false) String keyword,
                                  @RequestParam(value = "startDate", required = false) String startDate,
                                  @RequestParam(value = "endDate", required = false) String endDate,
                                  @RequestParam(value = "status", required = false) String status,
                                  HttpSession session, HttpServletResponse response) throws IOException {
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        ArrayList<com.library.bean.Lend> lends = lendService.searchMyLend(rc.getReaderId(), keyword, startDate, endDate, status);
        ExcelExportUtil util = new ExcelExportUtil("我的借阅历史");
        util.addHeader(new String[]{"借阅流水号", "图书名", "作者", "借出日期", "归还日期", "状态"});
        for (com.library.bean.Lend l : lends) {
            String st;
            if (l.getBackDate() != null) {
                st = "已归还";
            } else if (l.getLendDate() != null && (System.currentTimeMillis() - l.getLendDate().getTime() > 30L * 86400000)) {
                st = "逾期未还";
            } else {
                st = "借出中";
            }
            util.addRow(new Object[]{
                    l.getSer_num(),
                    l.getBookName(),
                    null,
                    l.getLendDate(),
                    l.getBackDate(),
                    st
            });
        }
        util.write(response, "my_lend_history.xlsx");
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
        // 计算滞纳金（粗略：0.5 元/天）
        double totalFine = 0;
        for (com.library.bean.Lend l : overdue) {
            // overdue_days 字段在 SQL 中计算
        }
        mv.addObject("overdueList", overdue);
        mv.addObject("credit", creditService.getCreditInfo(rc.getReaderId()));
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
