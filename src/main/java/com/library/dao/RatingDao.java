/**
 * 作用：图书评分数据访问层。
 */
package com.library.dao;

import com.library.bean.Rating;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.Map;

@Repository
public class RatingDao {
    private static final String NAMESPACE = "com.library.dao.InteractionMapper.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public Rating getByReaderAndBook(long readerId, long bookId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getRatingByReaderAndBook", params(readerId, bookId));
    }

    public int add(Rating rating) {
        return sqlSessionTemplate.insert(NAMESPACE + "addRating", rating);
    }

    public int update(Rating rating) {
        return sqlSessionTemplate.update(NAMESPACE + "updateRating", rating);
    }

    public Map<String, Object> getSummary(long bookId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getRatingSummary", bookId);
    }

    private Map<String, Object> params(long readerId, long bookId) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        params.put("bookId", bookId);
        return params;
    }
}
