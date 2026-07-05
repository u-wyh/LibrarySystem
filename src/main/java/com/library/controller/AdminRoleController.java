/**
 * 作用：系统管理员 - 角色管理 Controller
 * 路由：/admin_role_mgmt.html(列表) / admin_role_add.html(新增) / admin_role_edit.html(编辑)
 *       /admin_role_delete.html(删除) / admin_role_assign_perm.html(分配权限)
 */
package com.library.controller;

import com.library.bean.Admin;
import com.library.bean.SysPermission;
import com.library.bean.SysRole;
import com.library.service.RoleService;
import com.library.service.SystemLogService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
public class AdminRoleController {

    @Autowired
    private RoleService roleService;

    @Autowired
    private SystemLogService systemLogService;

    /**
     * 角色管理首页：列出所有角色 + 全部权限（用于编辑时勾选）
     */
    @RequestMapping(value = "/admin_role_mgmt.html", method = RequestMethod.GET)
    public ModelAndView roleMgmt() {
        List<SysRole> roles = roleService.getAllRoles();
        List<SysPermission> permissions = roleService.getAllPermissions();

        for (SysRole role : roles) {
            List<SysPermission> granted = roleService.getPermissionsByRoleId(role.getRoleId());
            role.setPermissionCount(granted == null ? 0 : granted.size());
        }

        ModelAndView mv = new ModelAndView("admin_role_mgmt");
        mv.addObject("roles", roles);
        mv.addObject("permissions", permissions);
        return mv;
    }

    /**
     * 新增自定义角色 + 分配权限
     */
    @RequestMapping(value = "/admin_role_add.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> addRole(@RequestParam("roleName") String roleName,
                                       @RequestParam(value = "roleDesc", required = false) String roleDesc,
                                       HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        if (roleName == null || roleName.trim().isEmpty()) {
            res.put("stateCode", 0);
            res.put("msg", "角色名称不能为空");
            return res;
        }
        if (roleService.getRoleByName(roleName.trim()) != null) {
            res.put("stateCode", 0);
            res.put("msg", "角色名称已存在");
            return res;
        }

        SysRole role = new SysRole();
        role.setRoleName(roleName.trim());
        role.setRoleDesc(roleDesc == null ? "" : roleDesc.trim());
        boolean ok = roleService.addRole(role);

        // addRole 的 mapper 已 useGeneratedKeys 回填 roleId
        Integer newRoleId = role.getRoleId();
        List<String> permIds = permissionCodesFromRequest(request);
        if (ok && newRoleId != null && permIds != null) {
            for (String permCode : permIds) {
                SysPermission perm = findPermByCode(permCode);
                if (perm != null) {
                    roleService.addPermissionToRole(newRoleId, perm.getPermId());
                }
            }
        }

        // 写日志
        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog("ROLE_MGMT", "ADMIN", admin.getAdminId(), admin.getUsername(),
                    "新增角色 " + roleName, "ROLE", newRoleId == null ? null : newRoleId.longValue(), null, request);
        }

        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "新增成功" : "新增失败");
        return res;
    }

    /**
     * 编辑自定义角色（ID>=5）+ 重新分配权限
     */
    @RequestMapping(value = "/admin_role_edit.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> editRole(@RequestParam("roleId") Integer roleId,
                                        @RequestParam(value = "roleDesc", required = false) String roleDesc,
                                        HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        if (roleId == null || roleId <= 4) {
            res.put("stateCode", 0);
            res.put("msg", "系统预设角色不允许编辑");
            return res;
        }
        SysRole role = roleService.getRoleById(roleId);
        if (role == null) {
            res.put("stateCode", 0);
            res.put("msg", "角色不存在");
            return res;
        }
        role.setRoleDesc(roleDesc == null ? "" : roleDesc.trim());
        boolean ok = roleService.updateRole(role);
        List<String> permIds = permissionCodesFromRequest(request);

        if (ok && permIds != null) {
            // 先清空再重设
            List<SysPermission> current = roleService.getPermissionsByRoleId(roleId);
            for (SysPermission p : current) {
                roleService.removePermissionFromRole(roleId, p.getPermId());
            }
            for (String permCode : permIds) {
                SysPermission perm = findPermByCode(permCode);
                if (perm != null) {
                    roleService.addPermissionToRole(roleId, perm.getPermId());
                }
            }
        }

        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog("ROLE_MGMT", "ADMIN", admin.getAdminId(), admin.getUsername(),
                    "编辑角色 ID=" + roleId, "ROLE", roleId.longValue(), null, request);
        }

        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "编辑成功" : "编辑失败");
        return res;
    }

    /**
     * 删除自定义角色（ID>=5）
     */
    @RequestMapping(value = "/admin_role_delete.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> deleteRole(@RequestParam("roleId") Integer roleId, HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        if (roleId == null || roleId <= 4) {
            res.put("stateCode", 0);
            res.put("msg", "系统预设角色不允许删除");
            return res;
        }
        boolean ok = roleService.deleteRole(roleId);
        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog(ok ? "ROLE_MGMT" : "ROLE_MGMT_FAIL", "ADMIN",
                    admin.getAdminId(), admin.getUsername(),
                    ok ? "删除角色 ID=" + roleId : "删除角色失败 ID=" + roleId,
                    "ROLE", roleId.longValue(), null, request);
        }
        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "删除成功" : "删除失败");
        return res;
    }

    /**
     * 给角色加载已分配权限（编辑 modal 打开时回填勾选状态）
     */
    @RequestMapping(value = "/admin_role_granted.html", method = RequestMethod.GET)
    @ResponseBody
    public Map<String, Object> granted(@RequestParam("roleId") Integer roleId) {
        Map<String, Object> res = new HashMap<>();
        SysRole role = roleService.getRoleById(roleId);
        if (role == null) {
            res.put("stateCode", 0);
            res.put("msg", "角色不存在");
            return res;
        }
        List<SysPermission> granted = roleService.getPermissionsByRoleId(roleId);
        res.put("stateCode", 1);
        res.put("role", role);
        res.put("granted", granted);
        return res;
    }

    private SysPermission findPermByCode(String permCode) {
        if (permCode == null) return null;
        for (SysPermission p : roleService.getAllPermissions()) {
            if (permCode.equals(p.getPermCode())) {
                return p;
            }
        }
        return null;
    }

    private List<String> permissionCodesFromRequest(HttpServletRequest request) {
        if (request == null) return null;
        String[] values = request.getParameterValues("permIds");
        if (values == null) {
            values = request.getParameterValues("permIds[]");
        }
        if (values == null || values.length == 0) {
            return null;
        }
        return java.util.Arrays.asList(values);
    }

    private Admin currentAdmin(HttpServletRequest request) {
        if (request == null) return null;
        Object o = request.getSession().getAttribute("admin");
        return o instanceof Admin ? (Admin) o : null;
    }
}
