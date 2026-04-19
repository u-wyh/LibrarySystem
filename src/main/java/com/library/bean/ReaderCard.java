/**
 * 作用：读者证实体类，保存读者登录凭证信息，连接读者档案与登录模块。
 */
package com.library.bean;

import java.io.Serializable;

public class ReaderCard implements Serializable {

    private long reader_id;
    private String username;
    private String password;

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
     * 获取名称。
     */
    public String getName() {
        return username;
    }

    /**
     * 设置名称。
     */
    public void setName(String username) {
        this.username = username;
    }

    /**
     * 获取密码。
     */
    public String getPassword() {
        return password;
    }

    /**
     * 设置密码。
     */
    public void setPassword(String password) {
        this.password = password;
    }
}
