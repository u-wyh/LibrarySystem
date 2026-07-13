<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：后台评论管理页面，供管理员查看并删除不合适的评论。 --%>
<html>
<head>
    <title>评论管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}/admin_header.html'); });</script>
    <style>
        body { margin:0; padding-top:80px; background:#f4f8ff; }
        .page-wrap { width:94%; margin:28px auto; }
        .page-card { background:#fff; border-radius:16px; box-shadow:0 16px 40px rgba(18,33,60,.12); overflow:hidden; }
        .page-head { padding:20px 24px; border-bottom:1px solid #e9edf4; }
        .page-head h3 { margin:0; }
        .table { margin:0; }
        .table th { background:#f6f9fd; }
        .table th, .table td { padding:12px !important; vertical-align:middle !important; }
        .comment { max-width:420px; white-space:normal; word-break:break-word; }
        .rating { color:#f0ad4e; font-weight:700; }
        .notice { margin:16px 20px 0; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap"><div class="page-card">
    <div class="page-head"><h3>图书评论管理</h3></div>
    <c:if test="${not empty succ}"><div class="alert alert-success notice">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger notice">${error}</div></c:if>
    <c:choose>
        <c:when test="${empty reviews}"><div class="text-center text-muted" style="padding:60px;">暂无评论</div></c:when>
        <c:otherwise>
            <div class="table-responsive"><table class="table table-hover">
                <thead><tr><th>编号</th><th>图书</th><th>读者</th><th>评分</th><th>评论内容</th><th>评论时间</th><th>操作</th></tr></thead>
                <tbody><c:forEach items="${reviews}" var="item">
                <tr>
                    <td>${item.reviewId}</td>
                    <td><a href="${pageContext.request.contextPath}/admin_book_detail.html?bookId=${item.bookId}"><c:out value="${item.bookName}"/></a></td>
                    <td><c:out value="${item.readerName}"/>（${item.readerId}）</td>
                    <td><span class="rating">${item.score} ★</span></td>
                    <td class="comment"><c:out value="${item.content}"/></td>
                    <td><fmt:formatDate value="${item.reviewTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td><form method="post" action="${pageContext.request.contextPath}/review/delete" onsubmit="return confirm('确定删除这条评论吗？');">
                        <input type="hidden" name="reviewId" value="${item.reviewId}"><button class="btn btn-danger btn-xs" type="submit">删除</button>
                    </form></td>
                </tr>
                </c:forEach></tbody>
            </table></div>
        </c:otherwise>
    </c:choose>
</div></div>
</body>
</html>
