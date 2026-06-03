/**
 * 作用：读者信息实体类，维护读者个人资料，用于读者管理与个人中心展示。
 */
package com.library.bean;

import java.io.Serializable;
import java.util.Date;

public class ReaderInfo implements Serializable {

    private long reader_id;
    private String name;
    private String sex;
    private Date birth;
    private String address;
    private String reader_no;
    private String reader_type;
    private Integer roleId;   // 角色ID
    private String roleName;  // 角色名称（关联查询用）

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
        return name;
    }

    /**
     * 设置名称。
     */
    public void setName(String name) {
        this.name = name;
    }

    /**
     * 获取性别。
     */
    public String getSex() {
        return sex;
    }

    /**
     * 设置性别。
     */
    public void setSex(String sex) {
        this.sex = sex;
    }

    /**
     * 获取出生日期。
     */
    public Date getBirth() {
        return birth;
    }

    /**
     * 设置出生日期。
     */
    public void setBirth(Date birth) {
        this.birth = birth;
    }

    /**
     * 获取地址。
     */
    public String getAddress() {
        return address;
    }

    /**
     * 设置地址。
     */
    public void setAddress(String address) {
        this.address = address;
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
     * 获取角色ID。
     */
    public Integer getRoleId() {
        return roleId;
    }

    /**
     * 设置角色ID。
     */
    public void setRoleId(Integer roleId) {
        this.roleId = roleId;
    }

    /**
     * 获取角色名称。
     */
    public String getRoleName() {
        return roleName;
    }

    /**
     * 设置角色名称。
     */
    public void setRoleName(String roleName) {
        this.roleName = roleName;
    }

}
