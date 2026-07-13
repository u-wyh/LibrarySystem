/**
 * 作用：图书收藏实体，封装读者收藏关系及收藏列表展示字段。
 */
package com.library.bean;

import java.util.Date;

public class Favorite {
    private Long favoriteId;
    private Long readerId;
    private Long bookId;
    private Date createTime;
    private String bookName;
    private String author;
    private String publish;
    private String className;
    private Integer number;
    private Double averageRating;

    public Long getFavoriteId() { return favoriteId; }
    public void setFavoriteId(Long favoriteId) { this.favoriteId = favoriteId; }

    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }

    public Long getBookId() { return bookId; }
    public void setBookId(Long bookId) { this.bookId = bookId; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public String getBookName() { return bookName; }
    public void setBookName(String bookName) { this.bookName = bookName; }

    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }

    public String getPublish() { return publish; }
    public void setPublish(String publish) { this.publish = publish; }

    public String getClassName() { return className; }
    public void setClassName(String className) { this.className = className; }

    public Integer getNumber() { return number; }
    public void setNumber(Integer number) { this.number = number; }

    public Double getAverageRating() { return averageRating; }
    public void setAverageRating(Double averageRating) { this.averageRating = averageRating; }
}
