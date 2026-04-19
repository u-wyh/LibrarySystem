/**
 * 作用：图书实体类，封装图书基础信息和库存字段，贯穿图书增删改查流程。
 */
package com.library.bean;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class Book implements Serializable {

    private long book_id;
    private String name;
    private String author;
    private String publish;
    private String ISBN;
    private String introduction;
    private String language;
    private BigDecimal price;
    private Date pub_date;
    private int class_id;
    private String className;
    private int number;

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
     * 获取名称。
     */
    public String getName() {
        return name;
    }

    /**
     * 设置名称。
     */
    public void setName(String name) {
        this.name = name;
    }

    /**
     * 获取作者。
     */
    public String getAuthor() {
        return author;
    }

    /**
     * 设置作者。
     */
    public void setAuthor(String author) {
        this.author = author;
    }

    /**
     * 获取出版社。
     */
    public String getPublish() {
        return publish;
    }

    /**
     * 设置出版社。
     */
    public void setPublish(String publish) {
        this.publish = publish;
    }

    /**
     * 获取ISBN。
     */
    public String getIsbn() {
        return ISBN;
    }

    /**
     * 设置ISBN。
     */
    public void setIsbn(String isbn) {
        this.ISBN = isbn;
    }

    /**
     * 获取简介。
     */
    public String getIntroduction() {
        return introduction;
    }

    /**
     * 设置简介。
     */
    public void setIntroduction(String introduction) {
        this.introduction = introduction;
    }

    /**
     * 获取语言。
     */
    public String getLanguage() {
        return language;
    }

    /**
     * 设置语言。
     */
    public void setLanguage(String language) {
        this.language = language;
    }

    /**
     * 获取价格。
     */
    public BigDecimal getPrice() {
        return price;
    }

    /**
     * 设置价格。
     */
    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    /**
     * 获取出版日期。
     */
    public Date getPubdate() {
        return pub_date;
    }

    /**
     * 设置出版日期。
     */
    public void setPubdate(Date pub_date) {
        this.pub_date = pub_date;
    }

    /**
     * 获取分类编号。
     */
    public int getClassId() {
        return class_id;
    }

    /**
     * 设置分类编号。
     */
    public void setClassId(int class_id) {
        this.class_id = class_id;
    }

    /**
     * 获取分类名称。
     */
    public String getClassName() {
        return className;
    }

    /**
     * 设置分类名称。
     */
    public void setClassName(String className) {
        this.className = className;
    }

    /**
     * 获取库存数量。
     */
    public int getNumber() {
        return number;
    }

    /**
     * 设置库存数量。
     */
    public void setNumber(int number) {
        this.number = number;
    }
}
