/**
 * 作用：公告实体，对应 announcement 表。
 */
package com.library.bean;

import java.io.Serializable;
import java.util.Date;

public class Announcement implements Serializable {

    private long annId;
    private String title;
    private String content;
    private Long publisherId;
    private String publisherName;
    private String targetRoles;
    private String status;
    private Date publishTime;
    private Date updateTime;

    public long getAnnId() {
        return annId;
    }

    public void setAnnId(long annId) {
        this.annId = annId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public Long getPublisherId() {
        return publisherId;
    }

    public void setPublisherId(Long publisherId) {
        this.publisherId = publisherId;
    }

    public String getPublisherName() {
        return publisherName;
    }

    public void setPublisherName(String publisherName) {
        this.publisherName = publisherName;
    }

    public String getTargetRoles() {
        return targetRoles;
    }

    public void setTargetRoles(String targetRoles) {
        this.targetRoles = targetRoles;
    }

    public String getTargetText() {
        if (targetRoles == null || targetRoles.trim().isEmpty() || "ALL".equals(targetRoles)) {
            return "所有人";
        }
        String text = targetRoles;
        text = text.replace("TEACHER", "老师");
        text = text.replace("STUDENT", "学生");
        text = text.replace("ADMIN", "管理员");
        return text.replace(",", "、");
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Date getPublishTime() {
        return publishTime;
    }

    public void setPublishTime(Date publishTime) {
        this.publishTime = publishTime;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
    }
}
