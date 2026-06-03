/**
 * 作用：系统权限实体类
 */
package com.library.bean;

public class SysPermission {
    private Integer permId;
    private String permCode;
    private String permName;

    public SysPermission() {
    }

    public SysPermission(Integer permId, String permCode, String permName) {
        this.permId = permId;
        this.permCode = permCode;
        this.permName = permName;
    }

    public Integer getPermId() {
        return permId;
    }

    public void setPermId(Integer permId) {
        this.permId = permId;
    }

    public String getPermCode() {
        return permCode;
    }

    public void setPermCode(String permCode) {
        this.permCode = permCode;
    }

    public String getPermName() {
        return permName;
    }

    public void setPermName(String permName) {
        this.permName = permName;
    }

    @Override
    public String toString() {
        return "SysPermission{" +
                "permId=" + permId +
                ", permCode='" + permCode + '\'' +
                ", permName='" + permName + '\'' +
                '}';
    }
}