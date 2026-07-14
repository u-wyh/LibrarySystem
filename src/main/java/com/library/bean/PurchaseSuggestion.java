/**
 * 作用：图书荐购实体，对应 book_purchase_suggestion 表。
 */
package com.library.bean;

import java.util.Date;

public class PurchaseSuggestion {
    private Long suggId;
    private Long readerId;
    private String bookName;
    private String isbn;
    private String author;
    private String publisher;
    private String reason;
    private String status;     // 待审核 / 已通过 / 已驳回 / 已采购
    private String auditOpinion;
    private Date createDate;
    private String auditorName;   // 关联显示
    private Date auditDate;
    private String readerName;    // 关联显示

    public Long getSuggId() { return suggId; }
    public void setSuggId(Long suggId) { this.suggId = suggId; }

    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }

    public String getBookName() { return bookName; }
    public void setBookName(String bookName) { this.bookName = bookName; }

    public String getIsbn() { return isbn; }
    public void setIsbn(String isbn) { this.isbn = isbn; }

    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }

    public String getPublisher() { return publisher; }
    public void setPublisher(String publisher) { this.publisher = publisher; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getAuditOpinion() { return auditOpinion; }
    public void setAuditOpinion(String auditOpinion) { this.auditOpinion = auditOpinion; }

    public Date getCreateDate() { return createDate; }
    public void setCreateDate(Date createDate) { this.createDate = createDate; }

    public String getAuditorName() { return auditorName; }
    public void setAuditorName(String auditorName) { this.auditorName = auditorName; }

    public Date getAuditDate() { return auditDate; }
    public void setAuditDate(Date auditDate) { this.auditDate = auditDate; }

    public String getReaderName() { return readerName; }
    public void setReaderName(String readerName) { this.readerName = readerName; }
}
