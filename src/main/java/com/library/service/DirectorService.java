/**
 * 作用：馆长端全馆资产大盘数据聚合服务。
 */
package com.library.service;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Service;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class DirectorService {

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    private final ObjectMapper mapper = new ObjectMapper();

    /**
     * 顶部统计卡片数据。
     */
    public Map<String, Object> summary() {
        Map<String, Object> res = new HashMap<>();
        Integer totalBooks = sqlSessionTemplate.selectOne("com.library.dao.DirectorDao.totalBooks");
        Integer totalReaders = sqlSessionTemplate.selectOne("com.library.dao.DirectorDao.totalReaders");
        Integer monthlyLend = sqlSessionTemplate.selectOne("com.library.dao.DirectorDao.monthlyLend");
        Integer monthlyOverdue = sqlSessionTemplate.selectOne("com.library.dao.DirectorDao.monthlyOverdue");
        Integer monthlyAddBook = sqlSessionTemplate.selectOne("com.library.dao.DirectorDao.monthlyAddBook");

        res.put("totalBooks", nz(totalBooks));
        res.put("totalReaders", nz(totalReaders));
        res.put("monthlyLend", nz(monthlyLend));
        int ml = nz(monthlyLend);
        int mo = nz(monthlyOverdue);
        res.put("monthlyOverdueRate", ml == 0 ? 0 : Math.round(mo * 10000.0 / ml) / 100.0);
        res.put("monthlyAddBook", nz(monthlyAddBook));
        return res;
    }

    /**
     * 年度采购分类占比（按 class_name 统计本年新增图书）。
     */
    public String purchaseRatioJson() {
        List<Map<String, Object>> rows = sqlSessionTemplate.selectList("com.library.dao.DirectorDao.purchaseRatio");
        return toJson(rows);
    }

    /**
     * 月度借阅趋势（近 12 个月）。
     */
    public String monthlyTrendJson() {
        List<Map<String, Object>> rows = sqlSessionTemplate.selectList("com.library.dao.DirectorDao.monthlyTrend");
        return toJson(rows);
    }

    /**
     * 热门分类 Top10。
     */
    public String hotCategoryJson() {
        List<Map<String, Object>> rows = sqlSessionTemplate.selectList("com.library.dao.DirectorDao.hotCategory");
        return toJson(rows);
    }

    /**
     * 读者活跃度（按类型）。
     */
    public String readerActiveJson() {
        List<Map<String, Object>> rows = sqlSessionTemplate.selectList("com.library.dao.DirectorDao.readerActive");
        return toJson(rows);
    }

    private int nz(Integer v) { return v == null ? 0 : v; }

    private String toJson(Object o) {
        try {
            return mapper.writeValueAsString(o);
        } catch (JsonProcessingException e) {
            return "[]";
        }
    }
}
