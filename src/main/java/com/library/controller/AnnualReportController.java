/**
 * 作用：年度阅读报告与读者画像控制器。
 */
package com.library.controller;

import com.library.bean.AnnualReport;
import com.library.bean.ReaderCard;
import com.library.service.AnnualReportService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpSession;

@Controller
public class AnnualReportController {

    @Autowired
    private AnnualReportService annualReportService;

    @RequestMapping("/reader_annual_report.html")
    public ModelAndView annualReport(@RequestParam(value = "year", required = false) Integer year,
                                     HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_annual_report");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        int y = year == null ? annualReportService.currentYear() : year;
        AnnualReport report = annualReportService.getOrGenerate(rc.getReaderId(), y);
        mv.addObject("report", report);
        mv.addObject("year", y);
        mv.addObject("history", annualReportService.listByReader(rc.getReaderId()));
        return mv;
    }
}
