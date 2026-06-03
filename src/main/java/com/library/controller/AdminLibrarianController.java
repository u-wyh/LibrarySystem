/**
 * 作用：系统管理员 - 馆员账号管理 Controller
 * 路由：/admin_librarian_mgmt.html(列表) / admin_librarian_add.html(新增)
 *       /admin_librarian_edit.html(更新) / admin_librarian_delete.html(删除)
 *       /admin_librarian_status.html(启停)
 */
package com.library.controller;

import com.library.bean.Admin;
import com.library.bean.Librarian;
import com.library.bean.SysRole;
import com.library.service.LibrarianService;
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
public class AdminLibrarianController {

    @Autowired
    private LibrarianService librarianService;

    @Autowired
    private RoleService roleService;

    @Autowired
    private SystemLogService systemLogService;

    /**
     * 馆员管理首页
     */
    @RequestMapping(value = "/admin_librarian_mgmt.html", method = RequestMethod.GET)
    public ModelAndView librarianMgmt() {
        List<Librarian> librarians = librarianService.getAllLibrarians();
        List<SysRole> roles = roleService.getAllRoles();

        ModelAndView mv = new ModelAndView("admin_librarian_mgmt");
        mv.addObject("librarians", librarians);
        mv.addObject("roles", roles);
        return mv;
    }

    /**
     * 新增馆员账号
     */
    @RequestMapping(value = "/admin_librarian_add.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> addLibrarian(@RequestParam("name") String name,
                                           @RequestParam("employeeNo") String employeeNo,
                                           @RequestParam("password") String password,
                                           @RequestParam(value = "phone", required = false) String phone,
                                           @RequestParam(value = "email", required = false) String email,
                                           @RequestParam(value = "roleId", required = false) Integer roleId,
                                           @RequestParam(value = "status", required = false) Integer status,
                                           HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        if (name == null || name.trim().isEmpty()
                || employeeNo == null || employeeNo.trim().isEmpty()
                || password == null || password.isEmpty()) {
            res.put("stateCode", 0);
            res.put("msg", "姓名/工号/密码为必填项");
            return res;
        }
        if (librarianService.existsEmployeeNo(employeeNo.trim())) {
            res.put("stateCode", 0);
            res.put("msg", "工号已存在");
            return res;
        }

        Librarian lib = new Librarian();
        lib.setName(name.trim());
        lib.setEmployeeNo(employeeNo.trim());
        lib.setPassword(password);
        lib.setPhone(phone);
        lib.setEmail(email);
        lib.setRoleId(roleId == null ? 2 : roleId);
        lib.setStatus(status == null ? 1 : status);

        boolean ok = librarianService.addLibrarian(lib);

        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog(ok ? "LIBRARIAN_MGMT" : "LIBRARIAN_MGMT_FAIL", "ADMIN",
                    admin.getAdminId(), admin.getUsername(),
                    ok ? "新增馆员 " + name : "新增馆员失败 " + name,
                    "LIBRARIAN", lib.getLibId(), null, request);
        }
        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "新增成功" : "新增失败");
        return res;
    }

    /**
     * 更新馆员信息（不含密码，留空表示不修改）
     */
    @RequestMapping(value = "/admin_librarian_edit.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> editLibrarian(@RequestParam("libId") Long libId,
                                             @RequestParam("name") String name,
                                             @RequestParam(value = "phone", required = false) String phone,
                                             @RequestParam(value = "email", required = false) String email,
                                             @RequestParam(value = "roleId", required = false) Integer roleId,
                                             @RequestParam(value = "password", required = false) String password,
                                             HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        Librarian lib = librarianService.getLibrarianById(libId);
        if (lib == null) {
            res.put("stateCode", 0);
            res.put("msg", "馆员不存在");
            return res;
        }
        lib.setName(name == null ? lib.getName() : name.trim());
        lib.setPhone(phone);
        lib.setEmail(email);
        if (roleId != null) lib.setRoleId(roleId);
        if (password != null && !password.isEmpty()) lib.setPassword(password);

        boolean ok = librarianService.updateLibrarian(lib);

        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog(ok ? "LIBRARIAN_MGMT" : "LIBRARIAN_MGMT_FAIL", "ADMIN",
                    admin.getAdminId(), admin.getUsername(),
                    ok ? "编辑馆员 ID=" + libId : "编辑馆员失败 ID=" + libId,
                    "LIBRARIAN", libId, null, request);
        }
        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "更新成功" : "更新失败");
        return res;
    }

    /**
     * 拉取单个馆员信息（编辑 modal 回显用）
     */
    @RequestMapping(value = "/admin_librarian_get.html", method = RequestMethod.GET)
    @ResponseBody
    public Map<String, Object> getLibrarian(@RequestParam("libId") Long libId) {
        Map<String, Object> res = new HashMap<>();
        Librarian lib = librarianService.getLibrarianById(libId);
        if (lib == null) {
            res.put("stateCode", 0);
            res.put("msg", "馆员不存在");
            return res;
        }
        res.put("stateCode", 1);
        res.put("librarian", lib);
        return res;
    }

    /**
     * 删除馆员
     */
    @RequestMapping(value = "/admin_librarian_delete.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> deleteLibrarian(@RequestParam("libId") Long libId, HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        boolean ok = librarianService.deleteLibrarian(libId);

        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog(ok ? "LIBRARIAN_MGMT" : "LIBRARIAN_MGMT_FAIL", "ADMIN",
                    admin.getAdminId(), admin.getUsername(),
                    ok ? "删除馆员 ID=" + libId : "删除馆员失败 ID=" + libId,
                    "LIBRARIAN", libId, null, request);
        }
        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "删除成功" : "删除失败");
        return res;
    }

    /**
     * 启停馆员
     */
    @RequestMapping(value = "/admin_librarian_status.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> changeStatus(@RequestParam("libId") Long libId,
                                            @RequestParam("status") Integer status,
                                            HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        if (status == null || (status != 0 && status != 1)) {
            res.put("stateCode", 0);
            res.put("msg", "状态值非法");
            return res;
        }
        boolean ok = librarianService.updateStatus(libId, status);
        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog(ok ? "LIBRARIAN_MGMT" : "LIBRARIAN_MGMT_FAIL", "ADMIN",
                    admin.getAdminId(), admin.getUsername(),
                    ok ? "切换馆员状态 ID=" + libId + " -> " + status : "切换状态失败 ID=" + libId,
                    "LIBRARIAN", libId, null, request);
        }
        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "状态已更新" : "状态更新失败");
        return res;
    }

    private Admin currentAdmin(HttpServletRequest request) {
        if (request == null) return null;
        Object o = request.getSession().getAttribute("admin");
        return o instanceof Admin ? (Admin) o : null;
    }
}
