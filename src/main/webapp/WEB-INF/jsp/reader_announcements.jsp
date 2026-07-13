<%-- 作用：读者公告列表页。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>公告通知</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('reader_header.html'); });</script>
    <style>
        body { background:#f5f7fb; padding-top:90px; }
        .page-wrap { width:900px; margin:0 auto 40px; }
        .notice-item { background:#fff; border:1px solid #e7ebf0; border-radius:6px; padding:18px 22px; margin-bottom:12px; }
        .notice-title { font-size:18px; font-weight:600; color:#2c3e50; }
        .notice-meta { color:#8a95a3; font-size:13px; margin:8px 0; }
        .notice-content { color:#555; line-height:1.7; max-height:48px; overflow:hidden; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <h3>公告通知</h3>
    <c:if test="${not empty error}"><div class="alert alert-warning">${error}</div></c:if>
    <c:forEach var="a" items="${announcements}">
        <div class="notice-item">
            <a class="notice-title" href="reader_announcement_detail.html?annId=${a.annId}">${a.title}</a>
            <div class="notice-meta">
                ${empty a.publisherName ? '图书馆' : a.publisherName}
                · ${a.targetText}
                · <fmt:formatDate value="${a.publishTime}" pattern="yyyy-MM-dd HH:mm"/>
            </div>
            <div class="notice-content">${a.content}</div>
        </div>
    </c:forEach>
    <c:if test="${empty announcements}">
        <div class="alert alert-info">暂无公告</div>
    </c:if>
</div>
</body>
</html>
