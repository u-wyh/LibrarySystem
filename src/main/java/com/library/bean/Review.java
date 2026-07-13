/**
 * 作用：图书评论实体，封装评论内容、读者信息和关联评分。
 */
package com.library.bean;

import java.util.Date;

public class Review {
    private Long reviewId;
    private Long bookId;
    private Long readerId;
    private String content;
    private Date reviewTime;
    private Integer status;
    private String readerName;
    private String bookName;
    private Integer score;

    public Long getReviewId() { return reviewId; }
    public void setReviewId(Long reviewId) { this.reviewId = reviewId; }

    public Long getBookId() { return bookId; }
    public void setBookId(Long bookId) { this.bookId = bookId; }

    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public Date getReviewTime() { return reviewTime; }
    public void setReviewTime(Date reviewTime) { this.reviewTime = reviewTime; }

    public Integer getStatus() { return status; }
    public void setStatus(Integer status) { this.status = status; }

    public String getReaderName() { return readerName; }
    public void setReaderName(String readerName) { this.readerName = readerName; }

    public String getBookName() { return bookName; }
    public void setBookName(String bookName) { this.bookName = bookName; }

    public Integer getScore() { return score; }
    public void setScore(Integer score) { this.score = score; }
}
