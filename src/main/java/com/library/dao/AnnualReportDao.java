/**
 * 作用：年度阅读报告数据访问层。
 */
package com.library.dao;

import com.library.bean.AnnualReport;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class AnnualReportDao {

    private final static String NAMESPACE = "com.library.dao.AnnualReportDao.";
    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public int upsert(AnnualReport r) {
        int affected = sqlSessionTemplate.insert(NAMESPACE + "upsert", r);
        // 兼容 openGauss：不支持 PostgreSQL 的 ON CONFLICT (col-list) DO UPDATE 语法。
        // 如果 insert 因唯一约束被忽略（affected == 0），改为执行 update。
        if (affected == 0) {
            return sqlSessionTemplate.update(NAMESPACE + "update", r);
        }
        return affected;
    }

    public AnnualReport getByReaderYear(long readerId, int year) {
        Map<String, Object> p = new HashMap<>();
        p.put("readerId", readerId);
        p.put("year", year);
        return sqlSessionTemplate.selectOne(NAMESPACE + "getByReaderYear", p);
    }

    public List<AnnualReport> listByReader(long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listByReader", readerId);
    }

    /** 分类统计（按 class_name 分组统计借阅次数） */
    public List<Map<String, Object>> categoryStats(long readerId, int year) {
        Map<String, Object> p = new HashMap<>();
        p.put("readerId", readerId);
        p.put("year", year);
        return sqlSessionTemplate.selectList(NAMESPACE + "categoryStats", p);
    }

    /** 月度统计（按月聚合本年借阅） */
    public List<Map<String, Object>> monthlyStats(long readerId, int year) {
        Map<String, Object> p = new HashMap<>();
        p.put("readerId", readerId);
        p.put("year", year);
        return sqlSessionTemplate.selectList(NAMESPACE + "monthlyStats", p);
    }

    /** 基于读者本年借过分类，推荐同分类其他图书 */
    public List<Map<String, Object>> recommendBooks(long readerId, int year) {
        Map<String, Object> p = new HashMap<>();
        p.put("readerId", readerId);
        p.put("year", year);
        return sqlSessionTemplate.selectList(NAMESPACE + "recommendBooks", p);
    }
}
