/**
 * 作用：图书预约实体，对应 book_reservation 表。
 */
package com.library.bean;

import java.util.Date;

public class BookReservation {
    private Long resvId;
    private Long bookId;
    private Long readerId;
    private Date resvDate;
    private String status;     // 排队中 / 已锁定 / 已取消 / 已完成 / 已过期
    private Integer queueNo;   // 排队序号
    private Date lockExpire;   // 锁定到期时间（取书 48h 有效）
    private Date finishDate;

    // 关联展示
    private String bookName;
    private String readerName;
    private String readerNo;

    public Long getResvId() { return resvId; }
    public void setResvId(Long resvId) { this.resvId = resvId; }

    public Long getBookId() { return bookId; }
    public void setBookId(Long bookId) { this.bookId = bookId; }

    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }

    public Date getResvDate() { return resvDate; }
    public void setResvDate(Date resvDate) { this.resvDate = resvDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Integer getQueueNo() { return queueNo; }
    public void setQueueNo(Integer queueNo) { this.queueNo = queueNo; }

    public Date getLockExpire() { return lockExpire; }
    public void setLockExpire(Date lockExpire) { this.lockExpire = lockExpire; }

    public Date getFinishDate() { return finishDate; }
    public void setFinishDate(Date finishDate) { this.finishDate = finishDate; }

    public String getBookName() { return bookName; }
    public void setBookName(String bookName) { this.bookName = bookName; }

    public String getReaderName() { return readerName; }
    public void setReaderName(String readerName) { this.readerName = readerName; }

    public String getReaderNo() { return readerNo; }
    public void setReaderNo(String readerNo) { this.readerNo = readerNo; }
}
