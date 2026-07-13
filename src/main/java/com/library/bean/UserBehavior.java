/**
 * 作用：读者行为实体，记录与图书业务有关的搜索、借阅和互动行为。
 */
package com.library.bean;

import java.util.Date;

public class UserBehavior {
    private Long behaviorId;
    private Long readerId;
    private Long bookId;
    private String behaviorType;
    private String keyword;
    private Date behaviorTime;
    private String readerName;
    private String bookName;

    public Long getBehaviorId() { return behaviorId; }
    public void setBehaviorId(Long behaviorId) { this.behaviorId = behaviorId; }
    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }
    public Long getBookId() { return bookId; }
    public void setBookId(Long bookId) { this.bookId = bookId; }
    public String getBehaviorType() { return behaviorType; }
    public void setBehaviorType(String behaviorType) { this.behaviorType = behaviorType; }
    public String getKeyword() { return keyword; }
    public void setKeyword(String keyword) { this.keyword = keyword; }
    public Date getBehaviorTime() { return behaviorTime; }
    public void setBehaviorTime(Date behaviorTime) { this.behaviorTime = behaviorTime; }
    public String getReaderName() { return readerName; }
    public void setReaderName(String readerName) { this.readerName = readerName; }
    public String getBookName() { return bookName; }
    public void setBookName(String bookName) { this.bookName = bookName; }
}
