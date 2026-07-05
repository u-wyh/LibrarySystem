/**
 * 作用：角色权限服务层
 */
package com.library.service;

import com.library.bean.SysRole;
import com.library.bean.SysPermission;
import com.library.dao.RoleDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class RoleService {

    @Autowired
    private RoleDao roleDao;

    /**
     * 获取所有角色
     */
    public List<SysRole> getAllRoles() {
        return roleDao.getAllRoles();
    }

    /**
     * 根据角色ID获取角色
     */
    public SysRole getRoleById(Integer roleId) {
        return roleDao.getRoleById(roleId);
    }

    /**
     * 根据角色名称获取角色
     */
    public SysRole getRoleByName(String roleName) {
        return roleDao.getRoleByName(roleName);
    }

    /**
     * 获取角色拥有的权限列表
     */
    public List<SysPermission> getPermissionsByRoleId(Integer roleId) {
        return roleDao.getPermissionsByRoleId(roleId);
    }

    /**
     * 获取角色拥有的权限码列表
     */
    public List<String> getPermissionCodesByRoleId(Integer roleId) {
        List<SysPermission> permissions = roleDao.getPermissionsByRoleId(roleId);
        return permissions.stream().map(SysPermission::getPermCode).collect(Collectors.toList());
    }

    /**
     * 检查角色是否有指定权限
     */
    public boolean hasPermission(Integer roleId, String permCode) {
        return roleDao.hasPermission(roleId, permCode) > 0;
    }

    /**
     * 获取所有权限
     */
    public List<SysPermission> getAllPermissions() {
        return roleDao.getAllPermissions();
    }

    /**
     * 新增角色
     */
    public boolean addRole(SysRole role) {
        return roleDao.addRole(role) > 0;
    }

    /**
     * 更新角色
     */
    public boolean updateRole(SysRole role) {
        return roleDao.updateRole(role) > 0;
    }

    /**
     * 删除角色
     */
    public boolean deleteRole(Integer roleId) {
        // 不允许删除系统预设角色（ID 1-4）
        if (roleId != null && roleId >= 1 && roleId <= 4) {
            return false;
        }
        return roleDao.deleteRole(roleId) > 0;
    }

    /**
     * 为角色分配权限
     */
    public boolean addPermissionToRole(Integer roleId, Integer permId) {
        return roleDao.addPermissionToRole(roleId, permId) >= 0;
    }

    /**
     * 移除角色的权限
     */
    public boolean removePermissionFromRole(Integer roleId, Integer permId) {
        return roleDao.removePermissionFromRole(roleId, permId) > 0;
    }
}
