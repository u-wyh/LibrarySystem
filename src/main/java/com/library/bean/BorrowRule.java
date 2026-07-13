/**
 * 作用：借阅规则实体，按读者类型配置借阅上限、期限、逾期罚金和最低信用分。
 */
package com.library.bean;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class BorrowRule implements Serializable {
    private Long ruleId;
    private String readerType;
    private Integer maxBorrowCount;
    private Integer borrowDays;
    private BigDecimal finePerDay;
    private Integer minCreditScore;
    private Integer enabled;
    private Date updateTime;

    public Long getRuleId() {
        return ruleId;
    }

    public void setRuleId(Long ruleId) {
        this.ruleId = ruleId;
    }

    public String getReaderType() {
        return readerType;
    }

    public void setReaderType(String readerType) {
        this.readerType = readerType;
    }

    public Integer getMaxBorrowCount() {
        return maxBorrowCount == null ? 5 : maxBorrowCount;
    }

    public void setMaxBorrowCount(Integer maxBorrowCount) {
        this.maxBorrowCount = maxBorrowCount;
    }

    public Integer getBorrowDays() {
        return borrowDays == null ? 30 : borrowDays;
    }

    public void setBorrowDays(Integer borrowDays) {
        this.borrowDays = borrowDays;
    }

    public BigDecimal getFinePerDay() {
        return finePerDay == null ? new BigDecimal("0.50") : finePerDay;
    }

    public void setFinePerDay(BigDecimal finePerDay) {
        this.finePerDay = finePerDay;
    }

    public Integer getMinCreditScore() {
        return minCreditScore == null ? 60 : minCreditScore;
    }

    public void setMinCreditScore(Integer minCreditScore) {
        this.minCreditScore = minCreditScore;
    }

    public Integer getEnabled() {
        return enabled == null ? 1 : enabled;
    }

    public void setEnabled(Integer enabled) {
        this.enabled = enabled;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
    }
}
