/**
 * 作用：信用分数据访问层
 */
package com.library.dao;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.Map;

@Repository
public class CreditDao {

    private final static String NAMESPACE = "com.library.dao.CreditDao.";
    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    /**
     * 获取读者信用分信息
     */
    public Map<String, Object> getCreditInfo(long readerId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getCreditInfo", readerId);
    }

    /**
     * 初始化读者信用分（新增读者时调用）
     */
    public int initCredit(long readerId) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        return sqlSessionTemplate.insert(NAMESPACE + "initCredit", params);
    }

    /**
     * 增加信用分
     */
    public int addCredit(long readerId, int delta, String reason) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        params.put("delta", delta);
        params.put("reason", reason);
        return sqlSessionTemplate.update(NAMESPACE + "addCredit", params);
    }

    /**
     * 扣减信用分
     */
    public int deductCredit(long readerId, int delta, String reason) {
        return addCredit(readerId, -delta, reason);
    }

    /**
     * 设置信用分
     */
    public int setCredit(long readerId, int creditScore, String reason) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        params.put("creditScore", creditScore);
        params.put("reason", reason);
        return sqlSessionTemplate.update(NAMESPACE + "setCredit", params);
    }

    /**
     * 增加借阅次数
     */
    public int incrementBorrowed(long readerId) {
        return sqlSessionTemplate.update(NAMESPACE + "incrementBorrowed", readerId);
    }

    /**
     * 增加归还次数
     */
    public int incrementReturned(long readerId) {
        return sqlSessionTemplate.update(NAMESPACE + "incrementReturned", readerId);
    }

    /**
     * 增加罚金总额
     */
    public int addFineAmount(long readerId, double amount) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        params.put("amount", amount);
        return sqlSessionTemplate.update(NAMESPACE + "addFineAmount", params);
    }

    /**
     * 更新信用等级
     */
    public int updateCreditLevel(long readerId) {
        return sqlSessionTemplate.update(NAMESPACE + "updateCreditLevel", readerId);
    }

    /**
     * 获取所有读者的信用分信息
     */
    public java.util.List<Map<String, Object>> getAllCredits() {
        return sqlSessionTemplate.selectList(NAMESPACE + "getAllCredits");
    }
}