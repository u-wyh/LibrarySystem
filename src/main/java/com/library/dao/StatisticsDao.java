package com.library.dao;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class StatisticsDao {
    private static final String NAMESPACE = "com.library.dao.StatisticsDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public Map<String, Object> overview() {
        Map<String, Object> result = sqlSessionTemplate.selectOne(NAMESPACE + "overview");
        return result == null ? new HashMap<String, Object>() : result;
    }

    public List<Map<String, Object>> borrowTrend(int days) {
        return sqlSessionTemplate.selectList(NAMESPACE + "borrowTrend", days);
    }

    public List<Map<String, Object>> popularCategories(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "popularCategories", limit);
    }

    public List<Map<String, Object>> activeReaders(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "activeReaders", limit);
    }

    public List<Map<String, Object>> collectionStatus() {
        return sqlSessionTemplate.selectList(NAMESPACE + "collectionStatus");
    }
}
