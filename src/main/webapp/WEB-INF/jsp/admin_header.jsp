<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 作用：管理员端公共头部模板，统一后台导航菜单与会话入口。 --%>
<c:if test="${empty admin and empty librarian}">
    <script>
        window.top.location.href = '${pageContext.request.contextPath}/login.html';
    </script>
</c:if>
<style>
    .custom-header {
        position: fixed;
        z-index: 999;
        width: 100%;
        height: 80px;
        top: 0;
        left: 0;
        background: rgba(37, 198, 252, 0.85);
        backdrop-filter: blur(15px);
        -webkit-backdrop-filter: blur(15px);
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 0 50px;
        box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
        border-bottom: 1px solid rgba(255, 255, 255, 0.1);
    }
    .header-left {
        display: flex;
        align-items: center;
    }
    .header-center {
        flex: 1;
        text-align: center;
    }
    .header-right {
        display: flex;
        align-items: center;
        gap: 20px;
    }
    .header-logo {
        height: 55px;
        width: auto;
        margin-right: 15px;
    }
    .header-title {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 26px;
        font-weight: 600;
        color: white;
        white-space: nowrap;
        letter-spacing: 1px;
        text-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
        text-decoration: none;
    }
    .header-menu {
        list-style: none;
        margin: 0;
        padding: 0;
        display: inline-block;
    }
    .header-menu li {
        display: inline-block;
        margin: 0 6px;
    }
    .header-menu a {
        color: white;
        text-decoration: none;
        font-size: 14px;
        font-weight: 500;
        padding: 9px 16px;
        border-radius: 25px;
        transition: all 0.3s ease;
    }
    .header-menu a:hover {
        background: rgba(255, 255, 255, 0.25);
    }
    .header-user {
        color: white;
        font-size: 14px;
        font-weight: 500;
        padding: 8px 16px;
        border-radius: 20px;
        background: rgba(255, 255, 255, 0.15);
    }
    .header-btn {
        color: white;
        background: rgba(255, 255, 255, 0.2);
        border: 1px solid rgba(255, 255, 255, 0.3);
        padding: 8px 20px;
        border-radius: 25px;
        font-size: 14px;
        font-weight: 500;
        text-decoration: none;
        transition: all 0.3s ease;
    }
    .header-btn:hover {
        background: white;
        color: #25c6fc;
    }
</style>
<nav class="custom-header" role="navigation">
    <div class="header-left">
        <img src="${pageContext.request.contextPath}/static/img/logo.png" alt="Logo" class="header-logo">
        <c:choose>
            <c:when test="${not empty librarian}">
                <a href="${pageContext.request.contextPath}/lib/main.html" class="header-title">图书管理系统</a>
            </c:when>
            <c:otherwise>
                <a href="admin_main.html" class="header-title">图书管理系统</a>
            </c:otherwise>
        </c:choose>
    </div>
    <div class="header-center">
        <ul class="header-menu">
            <li><a href="admin_books.html">图书管理</a></li>
            <li><a href="allreaders.html">读者管理</a></li>
            <li><a href="lendlist.html">借还管理</a></li>
            <li class="dropdown" style="display:inline-block;margin:0 6px;">
                <a href="#" class="dropdown-toggle" data-toggle="dropdown">互动管理 <span class="caret"></span></a>
                <ul class="dropdown-menu" style="min-width:150px;background:rgba(37,198,252,.95);">
                    <li><a href="admin_reviews.html" style="color:white;padding:10px 20px;">评论管理</a></li>
                    <li><a href="admin_rank.html" style="color:white;padding:10px 20px;">热门榜单</a></li>
                    <li><a href="behavior" style="color:white;padding:10px 20px;">行为分析</a></li>
                    <li><a href="admin_profiles.html" style="color:white;padding:10px 20px;">用户画像</a></li>
                    <li><a href="admin_suggestions.html" style="color:white;padding:10px 20px;">荐购处理</a></li>
                </ul>
            </li>
            <!-- 系统管理菜单 - 仅系统管理员可见 -->
            <c:if test="${roleName == 'SYSTEM_ADMIN'}">
                <li class="dropdown" style="display: inline-block; margin: 0 6px;">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown" style="background: rgba(255,255,255,0.15); border-radius: 25px; padding: 9px 20px;">
                        系统管理 <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu" style="min-width: 150px; background: rgba(37, 198, 252, 0.95);">
                        <li><a href="admin_role_mgmt.html" style="color: white; padding: 10px 20px;">角色管理</a></li>
                        <li><a href="admin_librarian_mgmt.html" style="color: white; padding: 10px 20px;">馆员管理</a></li>
                        <li><a href="admin_announcements.html" style="color: white; padding: 10px 20px;">公告管理</a></li>
                        <li><a href="admin_notifications.html" style="color: white; padding: 10px 20px;">提醒中心</a></li>
                        <li><a href="admin_borrow_rules.html" style="color: white; padding: 10px 20px;">借阅规则</a></li>
                        <li><a href="admin_credit_list.html" style="color: white; padding: 10px 20px;">信用分管理</a></li>
                        <li><a href="admin_system_log.html" style="color: white; padding: 10px 20px;">系统日志</a></li>
                        <li><a href="admin_data_backup.html" style="color: white; padding: 10px 20px;">数据备份</a></li>
                        <li><a href="director_dashboard.html" style="color: white; padding: 10px 20px;">资产大盘</a></li>
                        <li><a href="admin_statistics.html" style="color: white; padding: 10px 20px;">统计大屏</a></li>
                    </ul>
                </li>
            </c:if>
            <li><a href="admin_repasswd.html">密码修改</a></li>
        </ul>
    </div>
    <div class="header-right">
        <span class="header-user">
            <c:choose>
                <c:when test="${not empty admin}">${admin.username}</c:when>
                <c:when test="${not empty librarian}">${librarian.name}（${librarian.employeeNo}）</c:when>
                <c:otherwise>未登录</c:otherwise>
            </c:choose>
        </span>
        <c:choose>
            <c:when test="${not empty librarian}">
                <a href="${pageContext.request.contextPath}/lib/logout.html" class="header-btn">退出</a>
            </c:when>
            <c:otherwise>
                <a href="logout.html" class="header-btn">退出</a>
            </c:otherwise>
        </c:choose>
    </div>
</nav>
