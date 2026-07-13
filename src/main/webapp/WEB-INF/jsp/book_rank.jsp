<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：热门图书榜单页面，供读者和后台共用榜单数据。 --%>
<c:set var="rankBase" value="/rank"/>
<c:set var="headerPage" value="/reader_header.html"/>
<c:if test="${adminView}">
    <c:set var="rankBase" value="/admin_rank.html"/>
    <c:set var="headerPage" value="/admin_header.html"/>
</c:if>
<html>
<head>
    <title>热门图书榜单</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}${headerPage}'); });</script>
    <style>
        body { margin:0; padding-top:80px; background:#f4f8ff; color:#26384a; }
        .page-wrap { width:92%; max-width:1200px; margin:28px auto; }
        .rank-card { background:#fff; border-radius:16px; box-shadow:0 16px 40px rgba(18,33,60,.12); overflow:hidden; }
        .rank-head { padding:22px 24px 14px; border-bottom:1px solid #e9edf4; }
        .rank-head h3 { margin:0 0 16px; }
        .rank-tabs { display:flex; gap:8px; flex-wrap:wrap; }
        .rank-tabs a { padding:8px 16px; border-radius:20px; color:#557087; background:#edf4fb; text-decoration:none; }
        .rank-tabs a.active { color:#fff; background:#4d94ff; }
        .rank-table { margin:0; }
        .rank-table th { background:#f6f9fd; color:#52667a; }
        .rank-table th, .rank-table td { padding:13px 14px !important; vertical-align:middle !important; }
        .place { display:inline-flex; width:30px; height:30px; border-radius:50%; align-items:center; justify-content:center; background:#edf2f7; font-weight:700; }
        tr:nth-child(1) .place { background:#ffd666; color:#7a5200; }
        tr:nth-child(2) .place { background:#d9e2ec; color:#4b5d6b; }
        tr:nth-child(3) .place { background:#efbd8a; color:#734113; }
        .score { color:#f0ad4e; font-weight:700; }
        .empty { padding:60px; text-align:center; color:#8a98a8; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="rank-card">
        <div class="rank-head">
            <h3>热门图书榜单 <small>数据来自真实借阅、收藏与评分记录</small></h3>
            <div class="rank-tabs">
                <a class="${rankType == 'hot' ? 'active' : ''}" href="${pageContext.request.contextPath}${rankBase}?type=hot">综合热度榜</a>
                <a class="${rankType == 'borrow' ? 'active' : ''}" href="${pageContext.request.contextPath}${rankBase}?type=borrow">借阅榜</a>
                <a class="${rankType == 'favorite' ? 'active' : ''}" href="${pageContext.request.contextPath}${rankBase}?type=favorite">收藏榜</a>
                <a class="${rankType == 'rating' ? 'active' : ''}" href="${pageContext.request.contextPath}${rankBase}?type=rating">评分榜</a>
            </div>
        </div>
        <c:choose>
            <c:when test="${empty rankList}"><div class="empty">暂时没有榜单数据</div></c:when>
            <c:otherwise>
                <div class="table-responsive">
                    <table class="table table-hover rank-table">
                        <thead><tr><th>名次</th><th>图书</th><th>作者</th><th>分类</th><th>借阅量</th><th>收藏量</th><th>评分</th><th>综合热度</th><th>操作</th></tr></thead>
                        <tbody>
                        <c:forEach items="${rankList}" var="item" varStatus="status">
                            <tr>
                                <td><span class="place">${status.index + 1}</span></td>
                                <td><strong><c:out value="${item.bookName}"/></strong></td>
                                <td><c:out value="${item.author}"/></td>
                                <td><c:out value="${empty item.className ? '-' : item.className}"/></td>
                                <td>${item.borrowCount}</td>
                                <td>${item.favoriteCount}</td>
                                <td><span class="score">★ <fmt:formatNumber value="${item.averageRating}" pattern="0.0"/></span> (${item.ratingCount})</td>
                                <td><fmt:formatNumber value="${item.hotScore}" pattern="0.0"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${adminView}"><a class="btn btn-default btn-xs" href="${pageContext.request.contextPath}/admin_book_detail.html?bookId=${item.bookId}">详情</a></c:when>
                                        <c:otherwise><a class="btn btn-primary btn-xs" href="${pageContext.request.contextPath}/reader_book_detail.html?bookId=${item.bookId}">详情</a></c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>
</body>
</html>
