/**
 * 作用：注册资格实体类，记录可注册人员与审核状态，用于控制注册资格。
 */
package com.library.bean;

import java.io.Serializable;
import java.util.Date;

public class RegisterQualification implements Serializable {

    private long id;
    private String name;
    private String reader_no;
    private String reader_type;
    private int status;
    private Date createTime;

    /**
     * 获取编号。
     */
    public long getId() {
        return id;
    }

    /**
     * 设置编号。
     */
    public void setId(long id) {
        this.id = id;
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
     * 获取学号或工号。
     */
    public String getReaderNo() {
        return reader_no;
    }

    /**
     * 设置学号或工号。
     */
    public void setReaderNo(String readerNo) {
        this.reader_no = readerNo;
    }

    /**
     * 获取读者类型。
     */
    public String getReaderType() {
        return reader_type;
    }

    /**
     * 设置读者类型。
     */
    public void setReaderType(String readerType) {
        this.reader_type = readerType;
    }

    /**
     * 获取状态。
     */
    public int getStatus() {
        return status;
    }

    /**
     * 设置状态。
     */
    public void setStatus(int status) {
        this.status = status;
    }

    /**
     * 获取创建时间。
     */
    public Date getCreateTime() {
        return createTime;
    }

    /**
     * 设置创建时间。
     */
    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }
}
