/**
 * 作用：消息实体，对应 message_box 表。
 */
package com.library.bean;

import java.util.Date;

public class Message {
    private Long msgId;
    private Long readerId;
    private String title;
    private String content;
    private String msgType;   // OVERDUE_REMIND / PICKUP_NOTICE / SYSTEM / SUGGEST
    private Integer isRead;   // 0=未读，1=已读
    private Date createDate;

    public Long getMsgId() { return msgId; }
    public void setMsgId(Long msgId) { this.msgId = msgId; }

    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getMsgType() { return msgType; }
    public void setMsgType(String msgType) { this.msgType = msgType; }

    public Integer getIsRead() { return isRead; }
    public void setIsRead(Integer isRead) { this.isRead = isRead; }

    public Date getCreateDate() { return createDate; }
    public void setCreateDate(Date createDate) { this.createDate = createDate; }
}
