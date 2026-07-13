/**
 * 作用：图书评论与评分服务，负责输入校验和评论评分同步保存。
 */
package com.library.service;

import com.library.bean.Rating;
import com.library.bean.Review;
import com.library.dao.RatingDao;
import com.library.dao.ReviewDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

@Service
public class ReviewService {
    @Autowired
    private ReviewDao reviewDao;

    @Autowired
    private RatingDao ratingDao;

    @Autowired
    private BehaviorService behaviorService;

    @Transactional
    public boolean submit(long readerId, long bookId, Integer score, String content) {
        String normalizedContent = content == null ? "" : content.trim();
        if (score == null || score < 1 || score > 5) {
            throw new IllegalArgumentException("评分必须在1到5分之间");
        }
        if (normalizedContent.isEmpty()) {
            throw new IllegalArgumentException("评论内容不能为空");
        }
        if (normalizedContent.length() > 1000) {
            throw new IllegalArgumentException("评论内容不能超过1000字");
        }

        Rating rating = ratingDao.getByReaderAndBook(readerId, bookId);
        if (rating == null) {
            rating = new Rating();
            rating.setReaderId(readerId);
            rating.setBookId(bookId);
            rating.setScore(score);
            ratingDao.add(rating);
        } else {
            rating.setScore(score);
            ratingDao.update(rating);
        }

        Review review = reviewDao.getByReaderAndBook(readerId, bookId);
        if (review == null) {
            review = new Review();
            review.setReaderId(readerId);
            review.setBookId(bookId);
            review.setContent(normalizedContent);
            review.setStatus(1);
            reviewDao.add(review);
        } else {
            review.setContent(normalizedContent);
            review.setStatus(1);
            reviewDao.update(review);
        }

        behaviorService.record(readerId, bookId, BehaviorService.RATING, String.valueOf(score));
        behaviorService.record(readerId, bookId, BehaviorService.REVIEW, null);
        return true;
    }

    public Review getByReaderAndBook(long readerId, long bookId) {
        return reviewDao.getByReaderAndBook(readerId, bookId);
    }

    public List<Review> listVisibleByBook(long bookId) {
        return reviewDao.listVisibleByBook(bookId);
    }

    public List<Review> listAll() {
        return reviewDao.listAll();
    }

    public boolean delete(long reviewId) {
        return reviewDao.delete(reviewId) > 0;
    }

    public double getAverageRating(long bookId) {
        Object value = ratingSummary(bookId).get("averageRating");
        return value instanceof Number ? ((Number) value).doubleValue() : 0D;
    }

    public long getRatingCount(long bookId) {
        Object value = ratingSummary(bookId).get("ratingCount");
        return value instanceof Number ? ((Number) value).longValue() : 0L;
    }

    private Map<String, Object> ratingSummary(long bookId) {
        Map<String, Object> result = ratingDao.getSummary(bookId);
        return result == null ? new java.util.HashMap<String, Object>() : result;
    }
}
