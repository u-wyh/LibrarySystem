/**
 * 作用：借阅规则数据访问层。
 */
package com.library.dao;

import com.library.bean.BorrowRule;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.List;

@Repository
public class BorrowRuleDao {

    private static final String NAMESPACE = "com.library.dao.BorrowRuleDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public List<BorrowRule> listAll() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listAll");
    }

    public BorrowRule getByReaderType(String readerType) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getByReaderType", readerType);
    }

    public BorrowRule getByReaderId(long readerId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getByReaderId", readerId);
    }

    public int updateRule(BorrowRule rule) {
        return sqlSessionTemplate.update(NAMESPACE + "updateRule", rule);
    }
}
