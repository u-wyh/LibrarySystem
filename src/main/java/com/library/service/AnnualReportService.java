/**
 * 作用：年度阅读报告服务。统计分类分布、月度趋势，生成雷达图数据与推荐图书。
 */
package com.library.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.bean.AnnualReport;
import com.library.dao.AnnualReportDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Calendar;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class AnnualReportService {

    @Autowired
    private AnnualReportDao reportDao;

    private final ObjectMapper mapper = new ObjectMapper();
    /**
     * 精细化的雷达图维度（7 维），基于全部 22 个图书分类映射。
     * class_id 分布见 reader_books.html 的分类下拉框。
     */
    private static final List<String> RADAR_DIMS = Arrays.asList(
            "哲社法律",   // 1-5:  马列/哲学/社科/法律/军事
            "经济管理",   // 6:    经济
            "文化文学",   // 7-9:  文化/语言/文学
            "艺术",       // 10:   艺术
            "历史地理",   // 11:   历史地理
            "科学技术",   // 12-15,18-21: 自科/数理化/天文/生物/工业/交通/航空/环境
            "医农综合");   // 16,17,22: 医药/农业/综合

    /**
     * 分类名称 → 雷达维度索引映射表（覆盖全部 22 个分类）。
     */
    private static final Map<String, Integer> CLASS_TO_DIM = new LinkedHashMap<>();
    static {
        CLASS_TO_DIM.put("马克思主义", 0);
        CLASS_TO_DIM.put("哲学", 0);
        CLASS_TO_DIM.put("社会科学总论", 0);
        CLASS_TO_DIM.put("政治法律", 0);
        CLASS_TO_DIM.put("军事", 0);
        CLASS_TO_DIM.put("经济", 1);
        CLASS_TO_DIM.put("文化", 2);
        CLASS_TO_DIM.put("语言", 2);
        CLASS_TO_DIM.put("文学", 2);
        CLASS_TO_DIM.put("艺术", 3);
        CLASS_TO_DIM.put("历史地理", 4);
        CLASS_TO_DIM.put("自然科学总论", 5);
        CLASS_TO_DIM.put("数理科学和化学", 5);
        CLASS_TO_DIM.put("天文学、地球科学", 5);
        CLASS_TO_DIM.put("生物科学", 5);
        CLASS_TO_DIM.put("医药、卫生", 6);
        CLASS_TO_DIM.put("农业科学", 6);
        CLASS_TO_DIM.put("工业技术", 5);
        CLASS_TO_DIM.put("交通运输", 5);
        CLASS_TO_DIM.put("航空、航天", 5);
        CLASS_TO_DIM.put("环境科学", 5);
        CLASS_TO_DIM.put("综合", 6);
    }

    /**
     * 统计并写入报告（若无则生成；已有则刷新 generate_date）。
     */
    public AnnualReport generate(long readerId, int year) {
        List<Map<String, Object>> categories = reportDao.categoryStats(readerId, year);
        List<Map<String, Object>> monthly = reportDao.monthlyStats(readerId, year);
        List<Map<String, Object>> recommends = reportDao.recommendBooks(readerId, year);

        int total = 0;
        for (Map<String, Object> c : categories) {
            Object cnt = c.get("cnt");
            if (cnt instanceof Number) total += ((Number) cnt).intValue();
        }

        // 月度数据补齐 1..12
        Map<Integer, Integer> monthMap = new LinkedHashMap<>();
        for (int m = 1; m <= 12; m++) monthMap.put(m, 0);
        for (Map<String, Object> m : monthly) {
            Object mo = m.get("month");
            Object cnt = m.get("cnt");
            if (mo instanceof Number && cnt instanceof Number) {
                monthMap.put(((Number) mo).intValue(), ((Number) cnt).intValue());
            }
        }
        List<Integer> monthlyList = new ArrayList<>(monthMap.values());

        // 雷达图：把分类统计映射到 5 大维度（按分类名称关键字匹配）
        List<Integer> radar = buildRadar(categories);

        AnnualReport report = new AnnualReport();
        report.setReaderId(readerId);
        report.setYear(year);
        report.setTotalBorrowed(total);
        report.setCategoryStatsJson(toJson(categories));
        report.setMonthlyStatsJson(toJson(monthlyList));
        report.setRadarDataJson(toJson(radar));
        report.setRecommendBooksJson(toJson(recommends));
        reportDao.upsert(report);
        return report;
    }

    /**
     * 获取报告（不存在则即时生成；当前年份每次重新生成以确保数据最新）。
     */
    public AnnualReport getOrGenerate(long readerId, int year) {
        int curYear = currentYear();
        // 当前年份：每次都重新生成（借阅数据可能变化）；历史年份：有缓存则用缓存
        if (year == curYear) {
            return generate(readerId, year);
        }
        AnnualReport r = reportDao.getByReaderYear(readerId, year);
        if (r == null) {
            r = generate(readerId, year);
        }
        return r;
    }

    public List<AnnualReport> listByReader(long readerId) {
        return reportDao.listByReader(readerId);
    }

    public int currentYear() {
        return Calendar.getInstance().get(Calendar.YEAR);
    }

    /**
     * 雷达图维度（精细版）。基于 CLASS_TO_DIM 映射表，
     * 将全部 22 个图书分类映射到 7 个雷达维度。
     */
    private List<Integer> buildRadar(List<Map<String, Object>> categories) {
        int[] score = new int[RADAR_DIMS.size()];
        for (Map<String, Object> c : categories) {
            String name = c.get("name") == null ? "" : c.get("name").toString();
            int cnt = c.get("cnt") == null ? 0 : ((Number) c.get("cnt")).intValue();
            int idx = CLASS_TO_DIM.getOrDefault(name, 6); // 默认医农综合
            score[idx] += cnt;
        }
        // 归一化到 0-100
        int max = 1;
        for (int v : score) if (v > max) max = v;
        List<Integer> result = new ArrayList<>();
        for (int v : score) {
            result.add((int) Math.round(v * 100.0 / max));
        }
        return result;
    }

    private String toJson(Object o) {
        try {
            return mapper.writeValueAsString(o);
        } catch (JsonProcessingException e) {
            return "[]";
        }
    }
}
