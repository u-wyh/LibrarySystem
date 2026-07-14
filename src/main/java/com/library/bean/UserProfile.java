/**
 * 作用：用户兴趣画像实体，汇总读者偏好分类、常借作者和活跃度指标。
 */
package com.library.bean;

import java.util.Date;

public class UserProfile {
    private Long readerId;
    private String readerName;
    private String readerNo;
    private String readerType;
    private String preferredCategories;
    private String favoriteAuthors;
    private Integer borrowCount;
    private Integer favoriteCount;
    private Integer reviewCount;
    private Integer ratingCount;
    private Integer searchCount;
    private Integer viewCount;
    private Double averageRating;
    private Integer activeScore;
    private String activeLevel;
    private Date lastActiveTime;
    private Date updateTime;

    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }
    public String getReaderName() { return readerName; }
    public void setReaderName(String readerName) { this.readerName = readerName; }
    public String getReaderNo() { return readerNo; }
    public void setReaderNo(String readerNo) { this.readerNo = readerNo; }
    public String getReaderType() { return readerType; }
    public void setReaderType(String readerType) { this.readerType = readerType; }
    public String getPreferredCategories() { return preferredCategories; }
    public void setPreferredCategories(String preferredCategories) { this.preferredCategories = preferredCategories; }
    public String getFavoriteAuthors() { return favoriteAuthors; }
    public void setFavoriteAuthors(String favoriteAuthors) { this.favoriteAuthors = favoriteAuthors; }
    public Integer getBorrowCount() { return borrowCount; }
    public void setBorrowCount(Integer borrowCount) { this.borrowCount = borrowCount; }
    public Integer getFavoriteCount() { return favoriteCount; }
    public void setFavoriteCount(Integer favoriteCount) { this.favoriteCount = favoriteCount; }
    public Integer getReviewCount() { return reviewCount; }
    public void setReviewCount(Integer reviewCount) { this.reviewCount = reviewCount; }
    public Integer getRatingCount() { return ratingCount; }
    public void setRatingCount(Integer ratingCount) { this.ratingCount = ratingCount; }
    public Integer getSearchCount() { return searchCount; }
    public void setSearchCount(Integer searchCount) { this.searchCount = searchCount; }
    public Integer getViewCount() { return viewCount; }
    public void setViewCount(Integer viewCount) { this.viewCount = viewCount; }
    public Double getAverageRating() { return averageRating; }
    public void setAverageRating(Double averageRating) { this.averageRating = averageRating; }
    public Integer getActiveScore() { return activeScore; }
    public void setActiveScore(Integer activeScore) { this.activeScore = activeScore; }
    public String getActiveLevel() { return activeLevel; }
    public void setActiveLevel(String activeLevel) { this.activeLevel = activeLevel; }
    public Date getLastActiveTime() { return lastActiveTime; }
    public void setLastActiveTime(Date lastActiveTime) { this.lastActiveTime = lastActiveTime; }
    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }
}
