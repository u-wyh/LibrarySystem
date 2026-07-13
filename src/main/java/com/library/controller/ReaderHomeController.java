/**
 * 作用：读者首页（reader_main.jsp）数据装配。
 * 负责注入阅读画像速览与推荐图书。
 */
package com.library.controller;

import com.library.bean.AnnualReport;
import com.library.bean.ReaderCard;
import com.library.service.AnnualReportService;
import com.library.service.AnnouncementService;
import com.library.service.BookService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
public class ReaderHomeController {

    @Autowired
    private AnnualReportService annualReportService;

    @Autowired
    private AnnouncementService announcementService;

    @Autowired
    private BookService bookService;

    @RequestMapping("/reader_home.html")
    public ModelAndView home(HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_main");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        int year = annualReportService.currentYear();
        AnnualReport report = annualReportService.getOrGenerate(rc.getReaderId(), year);

        // 摘要信息（首页侧栏渲染）
        Map<String, Object> summary = new HashMap<>();
        summary.put("year", year);
        summary.put("totalBorrowed", report.getTotalBorrowed() == null ? 0 : report.getTotalBorrowed());
        summary.put("radarDataJson", report.getRadarDataJson() == null ? "[]" : report.getRadarDataJson());
        mv.addObject("summary", summary);

        // 推荐图书（从 report JSON 解析后转为 list<map>，此处使用 Jackson 反序列化）
        try {
            List<Map<String, Object>> recs = new com.fasterxml.jackson.databind.ObjectMapper()
                    .readValue(report.getRecommendBooksJson() == null ? "[]" : report.getRecommendBooksJson(),
                            new com.fasterxml.jackson.core.type.TypeReference<List<Map<String, Object>>>() {});
            mv.addObject("recommends", recs);
        } catch (Exception e) {
            mv.addObject("recommends", new java.util.ArrayList<>());
        }
        mv.addObject("announcements", announcementService.listLatestPublishedForRole((String) session.getAttribute("roleName"), 4));
        mv.addObject("recommendedBooks", bookService.getRecommendedBooks(6));
        return mv;
    }
}
