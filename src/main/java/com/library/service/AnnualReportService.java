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
    private static final List<String> RADAR_DIMS = Arrays.asList(
            "文学素养", "科技探索", "社科视野", "艺术鉴赏", "综合学习");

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
     * 雷达图维度。简单规则：
     * - 分类名称含"文学/小说/历史/古典/外国/现当代" → 文学素养
     * - 含"计算机/工程/数学/科技/物理/化学/医学" → 科技探索
     * - 含"哲学/政治/法律/经济/管理/社会/心理" → 社科视野
     * - 含"艺术/美术/音乐/摄影/设计/电影" → 艺术鉴赏
     * - 其它 → 综合学习
     */
    private List<Integer> buildRadar(List<Map<String, Object>> categories) {
        int[] score = new int[RADAR_DIMS.size()];
        for (Map<String, Object> c : categories) {
            String name = c.get("name") == null ? "" : c.get("name").toString();
            int cnt = c.get("cnt") == null ? 0 : ((Number) c.get("cnt")).intValue();
            int idx = mapToDimension(name);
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

    private int mapToDimension(String name) {
        if (name.matches(".*(文学|小说|历史|古典|外国|现当代|诗词|散文).*")) return 0;
        if (name.matches(".*(计算机|编程|工程|数学|科技|物理|化学|医学|生物|电子).*")) return 1;
        if (name.matches(".*(哲学|政治|法律|经济|管理|社会|心理|教育|金融).*")) return 2;
        if (name.matches(".*(艺术|美术|音乐|摄影|设计|电影|戏剧|绘画).*")) return 3;
        return 4;
    }

    private String toJson(Object o) {
        try {
            return mapper.writeValueAsString(o);
        } catch (JsonProcessingException e) {
            return "[]";
        }
    }
}
