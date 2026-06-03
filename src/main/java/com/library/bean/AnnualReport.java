/**
 * 作用：年度阅读报告实体，对应 reader_annual_report 表。
 */
package com.library.bean;

import java.util.Date;

public class AnnualReport {
    private Long reportId;
    private Long readerId;
    private Integer year;
    private Integer totalBorrowed;
    private String categoryStatsJson;   // 分类统计 JSON
    private String monthlyStatsJson;    // 月度统计 JSON
    private String radarDataJson;       // 雷达图数据 JSON
    private String recommendBooksJson;  // 推荐图书 JSON
    private Date generateDate;

    public Long getReportId() { return reportId; }
    public void setReportId(Long reportId) { this.reportId = reportId; }

    public Long getReaderId() { return readerId; }
    public void setReaderId(Long readerId) { this.readerId = readerId; }

    public Integer getYear() { return year; }
    public void setYear(Integer year) { this.year = year; }

    public Integer getTotalBorrowed() { return totalBorrowed; }
    public void setTotalBorrowed(Integer totalBorrowed) { this.totalBorrowed = totalBorrowed; }

    public String getCategoryStatsJson() { return categoryStatsJson; }
    public void setCategoryStatsJson(String categoryStatsJson) { this.categoryStatsJson = categoryStatsJson; }

    public String getMonthlyStatsJson() { return monthlyStatsJson; }
    public void setMonthlyStatsJson(String monthlyStatsJson) { this.monthlyStatsJson = monthlyStatsJson; }

    public String getRadarDataJson() { return radarDataJson; }
    public void setRadarDataJson(String radarDataJson) { this.radarDataJson = radarDataJson; }

    public String getRecommendBooksJson() { return recommendBooksJson; }
    public void setRecommendBooksJson(String recommendBooksJson) { this.recommendBooksJson = recommendBooksJson; }

    public Date getGenerateDate() { return generateDate; }
    public void setGenerateDate(Date generateDate) { this.generateDate = generateDate; }
}
