<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：读者“我的收藏”页面，展示并支持取消已收藏图书。 --%>
<html>
<head>
    <title>我的收藏</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}/reader_header.html'); });</script>
    <style>
        body { margin:0; padding-top:80px; background:#f4f8ff; color:#26384a; }
        .page-wrap { width:92%; max-width:1180px; margin:28px auto; }
        .page-card { background:rgba(255,255,255,.96); border-radius:16px; box-shadow:0 16px 40px rgba(18,33,60,.12); overflow:hidden; }
        .card-head { padding:20px 24px; border-bottom:1px solid #e9edf4; display:flex; justify-content:space-between; align-items:center; }
        .card-head h3 { margin:0; font-size:22px; }
        .favorite-grid { padding:22px; display:grid; grid-template-columns:repeat(auto-fill,minmax(280px,1fr)); gap:18px; }
        .book-card { border:1px solid #e5ebf3; border-radius:12px; padding:18px; background:#fff; transition:.2s; }
        .book-card:hover { transform:translateY(-2px); box-shadow:0 10px 24px rgba(45,112,190,.12); }
        .book-title { font-size:18px; font-weight:700; margin-bottom:10px; color:#26384a; }
        .book-meta { color:#6b7d90; line-height:1.9; min-height:76px; }
        .rating { color:#f0ad4e; font-weight:600; }
        .actions { display:flex; gap:8px; margin-top:14px; }
        .empty { padding:70px 20px; text-align:center; color:#8a98a8; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="page-card">
        <div class="card-head">
            <h3>我的收藏</h3>
            <span class="text-muted">共 ${favorites.size()} 本</span>
        </div>
        <c:choose>
            <c:when test="${empty favorites}">
                <div class="empty">
                    <p>还没有收藏图书</p>
                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/reader_books.html">去图书库看看</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="favorite-grid">
                    <c:forEach items="${favorites}" var="item">
                        <div class="book-card" id="favorite-${item.bookId}">
                            <div class="book-title"><c:out value="${item.bookName}"/></div>
                            <div class="book-meta">
                                作者：<c:out value="${item.author}"/><br>
                                分类：<c:out value="${empty item.className ? '-' : item.className}"/><br>
                                可借数量：${item.number}
                                <span class="rating pull-right">★ <fmt:formatNumber value="${item.averageRating}" pattern="0.0"/></span>
                            </div>
                            <div class="actions">
                                <a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/reader_book_detail.html?bookId=${item.bookId}">查看详情</a>
                                <button type="button" class="btn btn-default btn-sm btn-remove-favorite" data-book-id="${item.bookId}">取消收藏</button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>
<script>
    $('.btn-remove-favorite').click(function () {
        var button = $(this);
        $.post('${pageContext.request.contextPath}/favorite', {bookId: button.data('book-id'), action: 'remove'}, function (res) {
            if (res && res.ok && !res.favorite) {
                $('#favorite-' + button.data('book-id')).fadeOut(200, function () { location.reload(); });
            } else {
                alert(res && res.msg ? res.msg : '取消收藏失败');
            }
        }, 'json').fail(function () { alert('请求失败，请稍后重试'); });
    });
</script>
</body>
</html>
