/**
 * 作用：借阅实体类，记录借书人、图书、借出时间和归还状态，支撑借还业务。
 */
package com.library.bean;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class Lend implements Serializable {

    private long ser_num;
    private long book_id;
    private long reader_id;
    private Date lend_date;
    private Date back_date;
    private String book_name;
    private String reader_name;
    private String reader_no;
    private Integer overdue_days;
    private Integer borrow_days;
    private BigDecimal fine_amount;
    private BigDecimal fine_per_day;

    /**
     * 获取读者编号。
     */
    public long getReaderId() {
        return reader_id;
    }

    /**
     * 设置读者编号。
     */
    public void setReaderId(long reader_id) {
        this.reader_id = reader_id;
    }

    /**
     * 获取图书编号。
     */
    public long getBookId() {
        return book_id;
    }

    /**
     * 设置图书编号。
     */
    public void setBookId(long book_id) {
        this.book_id = book_id;
    }

    /**
     * 设置Sernum。
     */
    public void setSer_num(long ser_num) {
        this.ser_num = ser_num;
    }

    /**
     * 获取Back日期。
     */
    public Date getBackDate() {
        return back_date;
    }

    /**
     * 设置Back日期。
     */
    public void setBackDate(Date back_date) {
        this.back_date = back_date;
    }

    /**
     * 获取借阅记录日期。
     */
    public Date getLendDate() {
        return lend_date;
    }

    /**
     * 设置借阅记录日期。
     */
    public void setLendDate(Date lend_date) {
        this.lend_date = lend_date;
    }

    /**
     * 获取Sernum。
     */
    public long getSer_num() {
        return ser_num;
    }

    /**
     * 获取图书名称。
     */
    public String getBookName() {
        return book_name;
    }

    /**
     * 设置图书名称。
     */
    public void setBookName(String bookName) {
        this.book_name = bookName;
    }

    /**
     * 获取读者名称。
     */
    public String getReaderName() {
        return reader_name;
    }

    /**
     * 设置读者名称。
     */
    public void setReaderName(String readerName) {
        this.reader_name = readerName;
    }

    public String getReaderNo() {
        return reader_no;
    }

    public void setReaderNo(String readerNo) {
        this.reader_no = readerNo;
    }

    public Integer getOverdueDays() {
        return overdue_days;
    }

    public void setOverdueDays(Integer overdueDays) {
        this.overdue_days = overdueDays;
    }

    public Integer getBorrowDays() {
        return borrow_days;
    }

    public void setBorrowDays(Integer borrowDays) {
        this.borrow_days = borrowDays;
    }

    public BigDecimal getFineAmount() {
        return fine_amount == null ? BigDecimal.ZERO : fine_amount;
    }

    public void setFineAmount(BigDecimal fineAmount) {
        this.fine_amount = fineAmount;
    }

    public BigDecimal getFinePerDay() {
        return fine_per_day == null ? BigDecimal.ZERO : fine_per_day;
    }

    public void setFinePerDay(BigDecimal finePerDay) {
        this.fine_per_day = finePerDay;
    }
}
