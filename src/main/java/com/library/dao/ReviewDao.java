/**
 * 作用：图书评论数据访问层。
 */
package com.library.dao;

import com.library.bean.Review;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class ReviewDao {
    private static final String NAMESPACE = "com.library.dao.InteractionMapper.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public Review getByReaderAndBook(long readerId, long bookId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getReviewByReaderAndBook", params(readerId, bookId));
    }

    public int add(Review review) {
        return sqlSessionTemplate.insert(NAMESPACE + "addReview", review);
    }

    public int update(Review review) {
        return sqlSessionTemplate.update(NAMESPACE + "updateReview", review);
    }

    public List<Review> listVisibleByBook(long bookId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listVisibleReviewsByBook", bookId);
    }

    public List<Review> listAll() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listAllReviews");
    }

    public int delete(long reviewId) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteReview", reviewId);
    }

    private Map<String, Object> params(long readerId, long bookId) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        params.put("bookId", bookId);
        return params;
    }
}
