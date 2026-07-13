<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>馆员登录 - 图书管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.min.js"></script>
    <style>
        body {
            min-height: 100vh;
            background: #f5f7fa url("${pageContext.request.contextPath}/static/img/library.jpg") center/cover no-repeat fixed;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0;
            font-family: "Microsoft YaHei", Arial, sans-serif;
        }
        .login-panel {
            width: 380px;
            background: rgba(255, 255, 255, 0.94);
            border-radius: 8px;
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.18);
            padding: 32px;
        }
        .login-title {
            margin: 0 0 24px;
            text-align: center;
            font-size: 24px;
            font-weight: 600;
            color: #2f3a4a;
        }
        .form-control {
            height: 42px;
        }
        .btn-primary {
            height: 42px;
        }
    </style>
</head>
<body>
<div class="login-panel">
    <h1 class="login-title">馆员登录</h1>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>
    <form method="post" action="${pageContext.request.contextPath}/lib/loginCheck">
        <div class="form-group">
            <label for="employeeNo">工号</label>
            <input type="text" class="form-control" id="employeeNo" name="employeeNo" autocomplete="username" required>
        </div>
        <div class="form-group">
            <label for="password">密码</label>
            <input type="password" class="form-control" id="password" name="password" autocomplete="current-password" required>
        </div>
        <button type="submit" class="btn btn-primary btn-block">登录</button>
        <p class="text-center" style="margin-top:16px;">
            <a href="${pageContext.request.contextPath}/login.html">返回读者/管理员登录</a>
        </p>
    </form>
</div>
</body>
</html>
