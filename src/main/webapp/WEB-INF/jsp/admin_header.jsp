<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
        box-shadow: 0 4px 20px rgba(0,0,0,0.15);
        border-bottom: 1px solid rgba(255,255,255,0.1);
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
        cursor: default;
        margin-right: 15px;
        transition: transform 0.3s ease;
    }
    .header-logo:hover {
        transform: scale(1.05);
    }
    .header-title {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 26px;
        font-weight: 600;
        color: white;
        white-space: nowrap;
        letter-spacing: 1px;
        text-shadow: 0 2px 4px rgba(0,0,0,0.2);
        transition: all 0.3s ease;
    }
    .header-title:hover {
        color: rgba(255,255,255,0.9);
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
        margin: 0 8px;
    }
    .header-menu a {
        color: white;
        text-decoration: none;
        font-size: 15px;
        font-weight: 500;
        padding: 10px 20px;
        border-radius: 25px;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        position: relative;
        overflow: hidden;
    }
    .header-menu a::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background: rgba(255,255,255,0.2);
        border-radius: 25px;
        transform: scale(0);
        transition: transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        z-index: 0;
    }
    .header-menu a:hover::before {
        transform: scale(1);
    }
    .header-menu a:hover {
        color: white;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    }
    .header-menu a.active {
        background: rgba(255,255,255,0.25);
        color: white;
        font-weight: 600;
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    }
    .header-menu a.active::before {
        display: none;
    }
    .header-user {
        color: white;
        text-decoration: none;
        font-size: 14px;
        font-weight: 500;
        padding: 8px 16px;
        border-radius: 20px;
        transition: all 0.3s ease;
        background: rgba(255,255,255,0.15);
    }
    .header-user:hover {
        background: rgba(255,255,255,0.25);
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    }
    .header-btn {
        color: white;
        background: rgba(255,255,255,0.2);
        border: 1px solid rgba(255,255,255,0.3);
        padding: 8px 20px;
        border-radius: 25px;
        cursor: pointer;
        font-size: 14px;
        font-weight: 500;
        text-decoration: none;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    }
    .header-btn:hover {
        background: white;
        color: #25c6fc;
        transform: translateY(-2px);
        box-shadow: 0 6px 20px rgba(0,0,0,0.2);
    }
    .header-btn:active {
        transform: translateY(0);
    }
</style>
<nav class="custom-header" role="navigation">
    <div class="header-left">
        <img src="${pageContext.request.contextPath}/static/img/logo.png" alt="Logo" class="header-logo" onclick="return false;">
        <a href="admin_main.html" class="header-title">上海大学图书管理系统</a>
    </div>
    <div class="header-center">
        <ul class="header-menu">
            <li><a href="admin_books.html">图书管理</a></li>
            <li><a href="allreaders.html">读者管理</a></li>
            <li><a href="lendlist.html">借还管理</a></li>
            <li><a href="admin_repasswd.html">密码修改</a></li>
        </ul>
    </div>
    <div class="header-right">
        <span class="header-user">${admin.username}</span>
        <a href="logout.html" class="header-btn">退出</a>
    </div>
</nav>
