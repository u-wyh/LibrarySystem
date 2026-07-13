/**
 * 作用：读者行为采集与分析服务，行为采集失败时不影响原业务流程。
 */
package com.library.service;

import com.library.bean.UserBehavior;
import com.library.dao.BehaviorDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public class BehaviorService {
    public static final String SEARCH = "SEARCH";
    public static final String BORROW = "BORROW";
    public static final String FAVORITE = "FAVORITE";
    public static final String UNFAVORITE = "UNFAVORITE";
    public static final String RATING = "RATING";
    public static final String REVIEW = "REVIEW";
    public static final String VIEW = "VIEW";

    @Autowired
    private BehaviorDao behaviorDao;

    public boolean record(long readerId, Long bookId, String behaviorType, String keyword) {
        if (readerId <= 0 || behaviorType == null || behaviorType.trim().isEmpty()) {
            return false;
        }
        UserBehavior behavior = new UserBehavior();
        behavior.setReaderId(readerId);
        behavior.setBookId(bookId);
        behavior.setBehaviorType(behaviorType.trim());
        behavior.setKeyword(keyword == null ? null : keyword.trim());
        try {
            return behaviorDao.add(behavior) > 0;
        } catch (RuntimeException e) {
            return false;
        }
    }

    public List<Map<String, Object>> summarizeByType(Long readerId) {
        return behaviorDao.summarizeByType(readerId);
    }

    public List<Map<String, Object>> listTopReaders(int limit) {
        return behaviorDao.listTopReaders(normalizeLimit(limit));
    }

    public List<UserBehavior> listRecent(Long readerId, int limit) {
        return behaviorDao.listRecent(readerId, normalizeLimit(limit));
    }

    private int normalizeLimit(int limit) {
        return limit <= 0 ? 20 : Math.min(limit, 100);
    }
}
