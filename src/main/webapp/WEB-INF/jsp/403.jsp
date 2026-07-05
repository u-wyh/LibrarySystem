<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>403 - 无权限访问</title>
    <link href="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: #f5f7fa;
            display: flex;
            align-items: center;
            justify-content: center;
            height: 100vh;
            margin: 0;
        }
        .error-box {
            text-align: center;
            padding: 50px;
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 20px rgba(0,0,0,0.1);
        }
        .error-code {
            font-size: 120px;
            font-weight: bold;
            color: #ff6b6b;
            margin: 0;
        }
        .error-msg {
            font-size: 24px;
            color: #333;
            margin: 20px 0;
        }
        .error-desc {
            color: #666;
            margin-bottom: 30px;
        }
    </style>
</head>
<body>
    <div class="error-box">
        <h1 class="error-code">403</h1>
        <h2 class="error-msg">无权限访问</h2>
        <p class="error-desc">抱歉，您没有权限访问此页面。请联系管理员获取相应权限。</p>
        <a href="<c:url value="/"/>" class="btn btn-primary">返回首页</a>
        <a href="javascript:history.back()" class="btn btn-default">返回上一页</a>
    </div>
</body>
</html>