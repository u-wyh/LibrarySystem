/**
 * 作用：图书评分实体，对应读者对图书的 1 至 5 分评分记录。
 */
package com.library.bean;

import java.util.Date;

public class Rating {
    private Long ratingId;
    private Long bookId;
    private Long readerId;
    private Integer score;
    private Date rateTime;

    public Long getRatingId() { return ratingId; }
    public void setRatingId(Long ratingId) { this.ratingId = ratingId; }
    public Long getBookId() { return bookId; }
    public void setBookId(Long bookId) { this.bookId = bookId; }
    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }
    public Integer getScore() { return score; }
    public void setScore(Integer score) { this.score = score; }
    public Date getRateTime() { return rateTime; }
    public void setRateTime(Date rateTime) { this.rateTime = rateTime; }
}
