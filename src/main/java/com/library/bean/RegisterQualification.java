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

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getReaderNo() {
        return reader_no;
    }

    public void setReaderNo(String readerNo) {
        this.reader_no = readerNo;
    }

    public String getReaderType() {
        return reader_type;
    }

    public void setReaderType(String readerType) {
        this.reader_type = readerType;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }
}
