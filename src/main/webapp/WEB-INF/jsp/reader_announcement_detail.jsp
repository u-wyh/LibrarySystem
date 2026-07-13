<%-- 作用：读者公告详情页。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>${announcement.title}</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('reader_header.html'); });</script>
    <style>
        body { background:#f5f7fb; padding-top:90px; }
        .page-wrap { width:860px; margin:0 auto 40px; background:#fff; border:1px solid #e7ebf0; border-radius:6px; padding:30px 38px; }
        h2 { margin-top:0; color:#2c3e50; }
        .meta { color:#8a95a3; margin:12px 0 24px; }
        .content { color:#333; font-size:15px; line-height:1.9; white-space:pre-wrap; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <h2>${announcement.title}</h2>
    <div class="meta">
        ${empty announcement.publisherName ? '图书馆' : announcement.publisherName}
        · ${announcement.targetText}
        · <fmt:formatDate value="${announcement.publishTime}" pattern="yyyy-MM-dd HH:mm"/>
    </div>
    <div class="content">${announcement.content}</div>
    <hr>
    <a href="reader_announcements.html" class="btn btn-default">返回公告列表</a>
</div>
</body>
</html>
