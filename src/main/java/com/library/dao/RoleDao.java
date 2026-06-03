/**
 * 作用：角色权限数据访问层
 */
package com.library.dao;

import com.library.bean.SysRole;
import com.library.bean.SysPermission;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RoleDao {

    /**
     * 获取所有角色
     */
    List<SysRole> getAllRoles();

    /**
     * 根据角色ID获取角色
     */
    SysRole getRoleById(Integer roleId);

    /**
     * 根据角色名称获取角色
     */
    SysRole getRoleByName(String roleName);

    /**
     * 获取角色拥有的权限
     */
    List<SysPermission> getPermissionsByRoleId(Integer roleId);

    /**
     * 检查角色是否有指定权限
     */
    boolean hasPermission(Integer roleId, String permCode);

    /**
     * 获取所有权限
     */
    List<SysPermission> getAllPermissions();

    /**
     * 新增角色
     */
    int addRole(SysRole role);

    /**
     * 更新角色
     */
    int updateRole(SysRole role);

    /**
     * 删除角色
     */
    int deleteRole(Integer roleId);

    /**
     * 为角色分配权限
     */
    int addPermissionToRole(Integer roleId, Integer permId);

    /**
     * 移除角色的权限
     */
    int removePermissionFromRole(Integer roleId, Integer permId);
}