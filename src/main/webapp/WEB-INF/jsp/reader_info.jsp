<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：读者资料展示页，显示当前读者基本信息与账户信息。 --%>
<html>
<head>
    <title>个人信息</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $("#header").load("reader_header.html"); });</script>
    <style>
        body {
            background: linear-gradient(135deg, #74ABE2 0%, #5563DE 100%);
            background-attachment: fixed; margin:0; padding-top:70px;
            font-family: -apple-system, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
        }
        .page-wrap { max-width:640px; margin:40px auto; padding:0 16px; }
        .profile-card {
            background:#fff; border-radius:16px; overflow:hidden;
            box-shadow:0 4px 30px rgba(0,0,0,0.1); animation:fadeUp .4s ease;
        }
        @keyframes fadeUp { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:translateY(0)} }
        .profile-head {
            background: linear-gradient(135deg, #5563DE 0%, #74ABE2 100%);
            padding:28px 32px 24px; color:#fff; text-align:center;
        }
        .profile-head .avatar {
            width:64px; height:64px; border-radius:50%; background:rgba(255,255,255,0.2);
            display:flex; align-items:center; justify-content:center;
            font-size:32px; margin:0 auto 10px;
        }
        .profile-head h3 { margin:0; font-size:20px; font-weight:600; }
        .profile-head p { margin:4px 0 0; font-size:13px; opacity:0.85; }
        .profile-body { padding:8px 0; }
        .info-row {
            display:flex; padding:14px 28px; border-bottom:1px solid #f0f2f5;
            font-size:14px;
        }
        .info-row:last-child { border-bottom:none; }
        .info-label { width:110px; color:#8c8f9c; flex-shrink:0; }
        .info-value { color:#2c3e50; font-weight:500; }
        .profile-foot {
            padding:16px 28px 24px; text-align:center; border-top:1px solid #f0f2f5;
        }
        .profile-foot a {
            display:inline-block; padding:10px 32px; background:#5563DE; color:#fff;
            border-radius:10px; text-decoration:none; font-size:14px; font-weight:500;
            transition:0.2s;
        }
        .profile-foot a:hover { background:#4452c9; transform:translateY(-1px); }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="profile-card">
        <div class="profile-head">
            <div class="avatar">👤</div>
            <h3><c:out value="${readerinfo.name}"/></h3>
            <p><c:out value="${readerinfo.readerType}"/> · 证号 <c:out value="${readerinfo.readerId}"/></p>
        </div>
        <div class="profile-body">
            <div class="info-row">
                <span class="info-label">读者证号</span>
                <span class="info-value"><c:out value="${readerinfo.readerId}"/></span>
            </div>
            <div class="info-row">
                <span class="info-label">姓名</span>
                <span class="info-value"><c:out value="${readerinfo.name}"/></span>
            </div>
            <div class="info-row">
                <span class="info-label">性别</span>
                <span class="info-value"><c:out value="${readerinfo.sex}"/></span>
            </div>
            <div class="info-row">
                <span class="info-label">读者类型</span>
                <span class="info-value"><c:out value="${readerinfo.readerType}"/></span>
            </div>
            <div class="info-row">
                <span class="info-label">学号/工号</span>
                <span class="info-value"><c:out value="${readerinfo.readerNo}"/></span>
            </div>
            <div class="info-row">
                <span class="info-label">出生日期</span>
                <span class="info-value"><fmt:formatDate value="${readerinfo.birth}" pattern="yyyy-MM-dd"/></span>
            </div>
            <div class="info-row">
                <span class="info-label">地址</span>
                <span class="info-value"><c:out value="${readerinfo.address}"/></span>
            </div>
        </div>
        <div class="profile-foot">
            <a href="reader_info_edit.html">✏️ 修改信息</a>
        </div>
    </div>
</div>
</body>
</html>
