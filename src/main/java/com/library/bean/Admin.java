/**
 * 作用：管理员实体类，承载管理员登录身份与账号信息，在后台认证流程中使用。
 */
package com.library.bean;

public class Admin {

    private long admin_id;
    private String password;
    private String username;
    private Integer roleId;  // 角色ID
    private String roleName; // 角色名称（关联查询用）

    /**
     * 获取管理员编号。
     */
    public long getAdminId() {
        return admin_id;
    }

    /**
     * 设置管理员编号。
     */
    public void setAdminId(long admin_id) {
        this.admin_id = admin_id;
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

    /**
     * 获取用户名。
     */
    public String getUsername() {
        return username;
    }

    /**
     * 设置用户名。
     */
    public void setUsername(String username) {
        this.username = username;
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
