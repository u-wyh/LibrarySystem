/**
 * 作用：图书荐购数据访问层。
 */
package com.library.dao;

import com.library.bean.PurchaseSuggestion;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class PurchaseDao {

    private final static String NAMESPACE = "com.library.dao.PurchaseDao.";
    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public int addSuggestion(PurchaseSuggestion s) {
        return sqlSessionTemplate.insert(NAMESPACE + "addSuggestion", s);
    }

    public List<PurchaseSuggestion> listByReader(long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listByReader", readerId);
    }

    public List<PurchaseSuggestion> listAll() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listAll");
    }

    public PurchaseSuggestion getById(long suggId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getById", suggId);
    }

    public int auditSuggestion(Map<String, Object> p) {
        return sqlSessionTemplate.update(NAMESPACE + "auditSuggestion", p);
    }

    public Map<String, Object> suggestionStats() {
        return sqlSessionTemplate.selectOne(NAMESPACE + "suggestionStats");
    }

    public int deleteSuggestion(long suggId, long readerId) {
        Map<String, Object> p = new HashMap<>();
        p.put("suggId", suggId);
        p.put("readerId", readerId);
        return sqlSessionTemplate.delete(NAMESPACE + "deleteSuggestion", p);
    }
}
