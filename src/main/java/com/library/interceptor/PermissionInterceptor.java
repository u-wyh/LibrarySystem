/**
 * 作用：权限拦截器，基于角色ID验证用户是否有访问特定URL的权限
 */
package com.library.interceptor;

import com.library.bean.Admin;
import com.library.bean.Librarian;
import com.library.bean.ReaderCard;
import com.library.service.RoleService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.*;

public class PermissionInterceptor implements HandlerInterceptor {

    @Autowired
    private RoleService roleService;

    /**
     * URL-权限映射配置
     */
    private static final Map<String, List<String>> URL_PERMISSION_MAP = new HashMap<>();

    static {
        // 公开URL（无需登录）
        URL_PERMISSION_MAP.put("public", Arrays.asList(
            "/login.html",
            "/index.jsp",
            "/",
            "/api/loginCheck",
            "/api/sessionStatus",
            "/api/registerReader",
            "/api/v1/auth/login",
            "/api/v1/auth/register",
            "/lib/login.html",
            "/lib/loginCheck",
            "/static/",
            "/css/",
            "/js/",
            "/img/",
            "/favicon.ico"
        ));

        // 图书管理相关
        URL_PERMISSION_MAP.put("book:view", Arrays.asList(
            "/admin_books.html",
            "/reader_books.html",
            "/reader_querybook_do.html",
            "/admin_book_detail.html",
            "/reader_book_detail.html",
            "/lib/inventory.html"
        ));

        // 图书增删改
        URL_PERMISSION_MAP.put("book:create", Arrays.asList(
            "/book_add.html",
            "/book_add_do.html",
            "/book_import.html"
        ));

        URL_PERMISSION_MAP.put("book:edit", Arrays.asList(
            "/updatebook.html",
            "/book_edit_do.html",
            "/book_recommend_flag.html",
            "/lib/damage_report.html",
            "/lib/lost_report.html"
        ));

        URL_PERMISSION_MAP.put("book:delete", Arrays.asList(
            "/deletebook.html"
        ));

        // 读者管理
        URL_PERMISSION_MAP.put("reader:manage", Arrays.asList(
            "/allreaders.html",
            "/reader_add.html",
            "/reader_add_do.html",
            "/reader_import.html",
            "/reader_edit.html",
            "/reader_edit_do.html",
            "/reader_delete.html"
        ));

        URL_PERMISSION_MAP.put("reader:view_self", Arrays.asList(
            "/reader_info.html"
        ));

        URL_PERMISSION_MAP.put("reader:edit_self", Arrays.asList(
            "/reader_info_edit.html",
            "/reader_edit_do_r.html"
        ));

        // 借阅管理
        URL_PERMISSION_MAP.put("lend:view_all", Arrays.asList(
            "/lendlist.html",
            "/lend_export.html"
        ));

        URL_PERMISSION_MAP.put("lend:create", Arrays.asList(
            "/lendbook.html",
            "/ai/borrow"
        ));

        URL_PERMISSION_MAP.put("lend:return", Arrays.asList(
            "/returnbook.html",
            "/ai/return"
        ));

        URL_PERMISSION_MAP.put("lend:view_self", Arrays.asList(
            "/mylend.html",
            "/myLendHistory.html",
            "/myLendHistoryExport.html",
            "/reader_overdue_detail.html",
            "/ai/myLends"
        ));

        // 预约管理
        URL_PERMISSION_MAP.put("reserve:create", Arrays.asList(
            "/reservation/add.html"
        ));

        URL_PERMISSION_MAP.put("reserve:view_self", Arrays.asList(
            "/reservation/list.html"
        ));

        URL_PERMISSION_MAP.put("reserve:manage", Arrays.asList(
            "/lib/reservations.html",
            "/lib/pickup_confirm.html",
            "/lib/reservation_cancel.html"
        ));

        // 罚金处理
        URL_PERMISSION_MAP.put("fine:process", Arrays.asList(
            "/lib/fine_process.html"
        ));

        // 荐购
        URL_PERMISSION_MAP.put("purchase:create", Arrays.asList(
            "/reader_purchase.html",
            "/reader_purchase_do.html"
        ));

        URL_PERMISSION_MAP.put("purchase:approve", Arrays.asList(
            "/admin_suggestions.html",
            "/admin_suggestion_audit.html",
            "/lib/suggestions.html",
            "/lib/suggestion_approve.html",
            "/lib/suggestion_reject.html"
        ));

        // 消息
        URL_PERMISSION_MAP.put("message:view", Arrays.asList(
            "/reader_messages.html",
            "/reader_message_read.html",
            "/reader_message_read_all.html",
            "/reader_message_delete.html",
            "/api/unread_count.html"
        ));

        // 公告
        URL_PERMISSION_MAP.put("announcement:manage", Arrays.asList(
            "/admin_announcements.html",
            "/admin_announcement_add.html",
            "/admin_announcement_add_do.html",
            "/admin_announcement_edit.html",
            "/admin_announcement_edit_do.html",
            "/admin_announcement_delete.html",
            "/admin_announcement_status.html",
            "/admin_notifications.html",
            "/admin_notifications_generate.html",
            "/api/notifications/generate"
        ));

        URL_PERMISSION_MAP.put("announcement:view", Arrays.asList(
            "/reader_announcements.html",
            "/reader_announcement_detail.html"
        ));

        // 图书互动
        URL_PERMISSION_MAP.put("favorite:use", Arrays.asList(
            "/favorite",
            "/favorites.html"
        ));

        URL_PERMISSION_MAP.put("review:create", Arrays.asList(
            "/review"
        ));

        URL_PERMISSION_MAP.put("review:manage", Arrays.asList(
            "/admin_reviews.html",
            "/review/delete"
        ));

        URL_PERMISSION_MAP.put("rank:view", Arrays.asList(
            "/rank"
        ));

        URL_PERMISSION_MAP.put("rank:manage", Arrays.asList(
            "/admin_rank.html"
        ));

        URL_PERMISSION_MAP.put("behavior:view", Arrays.asList(
            "/behavior"
        ));

        URL_PERMISSION_MAP.put("profile:view", Arrays.asList(
            "/admin_profiles.html",
            "/admin_profile_refresh.html"
        ));

        // AI 功能
        URL_PERMISSION_MAP.put("ai:chat", Arrays.asList(
            "/chat.html",
            "/ai/chat"
        ));

        URL_PERMISSION_MAP.put("ai:search", Arrays.asList(
            "/ai/search",
            "/ai/initEmbedding"
        ));

        // 信用分
        URL_PERMISSION_MAP.put("credit:view_self", Arrays.asList(
            "/reader_credit.html",
            "/reader_credit_history.html"
        ));

        URL_PERMISSION_MAP.put("credit:manage", Arrays.asList(
            "/admin_credit_list.html",
            "/admin_credit_detail.html",
            "/lib/credit_list.html"
        ));

        URL_PERMISSION_MAP.put("borrow_rule:manage", Arrays.asList(
            "/admin_borrow_rules.html",
            "/admin_borrow_rule_update.html"
        ));

        // 系统管理
        URL_PERMISSION_MAP.put("sys:role_manage", Arrays.asList(
            "/admin_role_mgmt.html",
            "/admin_role_add.html",
            "/admin_role_edit.html",
            "/admin_role_delete.html",
            "/admin_role_granted.html"
        ));

        URL_PERMISSION_MAP.put("sys:librarian_manage", Arrays.asList(
            "/admin_librarian_mgmt.html",
            "/admin_librarian_add.html",
            "/admin_librarian_edit.html",
            "/admin_librarian_delete.html",
            "/admin_librarian_get.html",
            "/admin_librarian_status.html"
        ));

        URL_PERMISSION_MAP.put("sys:log_view", Arrays.asList(
            "/admin_system_log.html"
        ));

        URL_PERMISSION_MAP.put("sys:backup", Arrays.asList(
            "/admin_data_backup.html",
            "/admin_data_backup_do.html",
            "/admin_data_restore_do.html",
            "/admin_data_backup_download.html",
            "/admin_data_backup_delete.html"
        ));

        // 报告
        URL_PERMISSION_MAP.put("report:view_all", Arrays.asList(
            "/admin_main.html",
            "/lib/main.html",
            "/director_dashboard.html",
            "/admin_asset_dashboard.html",
            "/admin_run_expired_cleanup.html",
            "/admin_statistics.html",
            "/admin_cache_toggle.html",
            "/admin_cache_benchmark.html",
            "/api/statistics/overview",
            "/api/cache/status"
        ));

        URL_PERMISSION_MAP.put("report:view_self", Arrays.asList(
            "/reader_main.html",
            "/reader_home.html",
            "/reader_annual_report.html"
        ));

        // 密码修改
        URL_PERMISSION_MAP.put("password:change", Arrays.asList(
            "/admin_repasswd.html",
            "/reader_repasswd.html",
            "/admin_repasswd_do",
            "/reader_repasswd_do"
        ));
    }

    /**
     * 预处理：检查用户权限
     */
    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        String uri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = uri.substring(contextPath.length());

        if (isPublicPath(path)) {
            return true;
        }

        HttpSession session = request.getSession(false);
        Integer roleId = session == null ? null : (Integer) session.getAttribute("roleId");
        roleId = recoverRoleId(session, roleId);

        // 未登录，跳转到登录页
        if (roleId == null) {
            if (path.startsWith("/api/v1/")) {
                writeApiError(response, HttpServletResponse.SC_UNAUTHORIZED, "请先登录");
                return false;
            }
            if (isAjaxOrApiRequest(request, path)) {
                writeJsonError(response, HttpServletResponse.SC_UNAUTHORIZED, "登录已过期，请重新登录");
                return false;
            }
            response.sendRedirect(contextPath + "/login.html");
            return false;
        }

        // 检查URL需要的权限
        List<String> requiredPerms = findPermissionsByUrl(path);

        if (requiredPerms.isEmpty()) {
            // URL不在权限映射中，允许访问（兼容旧代码）
            return true;
        }

        // 检查角色是否有任一所需权限
        for (String perm : requiredPerms) {
            if (roleService.hasPermission(roleId, perm)) {
                return true;
            }
        }

        // 无权限，返回403
        if (path.startsWith("/api/v1/")) {
            writeApiError(response, HttpServletResponse.SC_FORBIDDEN, "当前账号没有访问该功能的权限");
            return false;
        }
        if (isAjaxOrApiRequest(request, path)) {
            writeJsonError(response, HttpServletResponse.SC_FORBIDDEN, "当前账号没有访问该功能的权限");
            return false;
        }
        request.getRequestDispatcher("/WEB-INF/jsp/403.jsp").forward(request, response);
        return false;
    }

    private Integer recoverRoleId(HttpSession session, Integer roleId) {
        if (roleId != null || session == null) {
            return roleId;
        }
        Object admin = session.getAttribute("admin");
        if (admin instanceof Admin && ((Admin) admin).getRoleId() != null) {
            roleId = ((Admin) admin).getRoleId();
        }
        Object librarian = session.getAttribute("librarian");
        if (roleId == null && librarian instanceof Librarian && ((Librarian) librarian).getRoleId() != null) {
            roleId = ((Librarian) librarian).getRoleId();
        }
        Object reader = session.getAttribute("readercard");
        if (roleId == null && reader instanceof ReaderCard) {
            roleId = 4;
        }
        if (roleId != null) {
            session.setAttribute("roleId", roleId);
        }
        return roleId;
    }

    private boolean isAjaxOrApiRequest(HttpServletRequest request, String path) {
        String requestedWith = request.getHeader("X-Requested-With");
        String accept = request.getHeader("Accept");
        return "XMLHttpRequest".equalsIgnoreCase(requestedWith)
                || (accept != null && accept.toLowerCase().contains("application/json"))
                || path.startsWith("/ai/")
                || path.startsWith("/api/");
    }

    private void writeJsonError(HttpServletResponse response, int status, String message) throws Exception {
        response.setStatus(status);
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"success\":false,\"error\":\"" + message + "\"}");
    }

    private void writeApiError(HttpServletResponse response, int status, String message) throws Exception {
        response.setStatus(status);
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"code\":" + status + ",\"message\":\"" + message + "\",\"data\":null}");
    }

    /**
     * 根据URL查找所需权限
     */
    private List<String> findPermissionsByUrl(String path) {
        List<String> result = new ArrayList<>();

        for (Map.Entry<String, List<String>> entry : URL_PERMISSION_MAP.entrySet()) {
            String permCode = entry.getKey();
            if ("public".equals(permCode)) continue;

            for (String urlPattern : entry.getValue()) {
                if (path.equals(urlPattern)) {
                    result.add(permCode);
                }
            }
        }

        return result;
    }

    private boolean isPublicPath(String path) {
        for (String publicPath : URL_PERMISSION_MAP.get("public")) {
            if ("/".equals(publicPath)) {
                if ("/".equals(path)) {
                    return true;
                }
            } else if (publicPath.endsWith("/")) {
                if (path.startsWith(publicPath)) {
                    return true;
                }
            } else if (path.equals(publicPath)) {
                return true;
            }
        }
        return false;
    }

    @Override
    public void postHandle(HttpServletRequest request, HttpServletResponse response, Object handler, ModelAndView modelAndView) throws Exception {
        // 不需要特殊处理
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex) throws Exception {
        // 不需要特殊处理
    }
}
