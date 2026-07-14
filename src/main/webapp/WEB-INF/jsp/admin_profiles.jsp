<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：管理员端用户兴趣画像页面，展示读者偏好与活跃度。 --%>
<html>
<head>
    <title>用户兴趣画像</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}/admin_header.html'); });</script>
    <style>
        body { margin:0; padding-top:80px; background:#f4f7fb; color:#26384a; }
        .page-wrap { width:94%; max-width:1320px; margin:26px auto; }
        .toolbar, .panel-box { background:#fff; border-radius:12px; box-shadow:0 10px 28px rgba(18,33,60,.10); }
        .toolbar { padding:18px 22px; margin-bottom:18px; display:flex; justify-content:space-between; gap:14px; align-items:center; }
        .toolbar h3 { margin:0; font-size:22px; font-weight:700; }
        .filter-form { display:flex; gap:8px; align-items:center; }
        .notice { margin:0 0 16px; }
        .layout { display:grid; grid-template-columns:1.15fr .85fr; gap:18px; align-items:start; }
        .panel-title { margin:0; padding:16px 20px; border-bottom:1px solid #e9edf4; font-size:17px; font-weight:700; }
        .table { margin:0; }
        .table th { background:#f7f9fc; color:#52667a; white-space:nowrap; }
        .table td, .table th { vertical-align:middle !important; }
        .profile-link { font-weight:700; color:#2f70b7; }
        .level { display:inline-block; min-width:58px; text-align:center; padding:4px 10px; border-radius:14px; font-size:12px; background:#edf4fb; color:#3776b8; }
        .level.high { background:#e8f7ef; color:#1f8b4c; }
        .level.mid { background:#fff4d6; color:#9b6b00; }
        .level.low { background:#edf4fb; color:#3776b8; }
        .detail { padding:18px 20px; }
        .metrics { display:grid; grid-template-columns:repeat(3, 1fr); gap:12px; margin-bottom:16px; }
        .metric { border:1px solid #e9edf4; border-radius:10px; padding:13px; background:#fbfdff; }
        .metric .name { color:#7b8da0; font-size:12px; }
        .metric .value { font-size:24px; font-weight:700; margin-top:4px; }
        .tag-line { line-height:1.8; margin-bottom:14px; }
        .sub-title { font-weight:700; margin:14px 0 8px; }
        .mini-list { padding:0; margin:0; list-style:none; }
        .mini-list li { display:flex; justify-content:space-between; padding:7px 0; border-bottom:1px solid #eef2f7; }
        .empty { padding:48px; text-align:center; color:#8a98a8; }
        @media (max-width:1000px) { .layout { grid-template-columns:1fr; } .toolbar { align-items:flex-start; flex-direction:column; } }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="toolbar">
        <h3>用户兴趣画像</h3>
        <form class="filter-form" method="get" action="${pageContext.request.contextPath}/admin_profiles.html">
            <input class="form-control" type="number" name="readerId" value="${readerId}" placeholder="输入读者编号查看详情">
            <button class="btn btn-primary" type="submit">查看</button>
            <a class="btn btn-default" href="${pageContext.request.contextPath}/admin_profiles.html">全部</a>
            <a class="btn btn-success" href="${pageContext.request.contextPath}/admin_profile_refresh.html">刷新画像</a>
        </form>
    </div>
    <c:if test="${not empty succ}"><div class="alert alert-success notice">${succ}</div></c:if>
    <div class="layout">
        <div class="panel-box">
            <div class="panel-title">读者画像列表</div>
            <div class="table-responsive">
                <table class="table table-hover">
                    <thead>
                    <tr><th>读者</th><th>类型</th><th>偏好分类</th><th>常借作者</th><th>借阅</th><th>收藏</th><th>活跃度</th><th>操作</th></tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${profiles}" var="item">
                        <tr>
                            <td><a class="profile-link" href="${pageContext.request.contextPath}/admin_profiles.html?readerId=${item.readerId}"><c:out value="${item.readerName}"/></a><br><small>${item.readerId} / <c:out value="${item.readerNo}"/></small></td>
                            <td><c:out value="${item.readerType}"/></td>
                            <td><c:out value="${item.preferredCategories}"/></td>
                            <td><c:out value="${item.favoriteAuthors}"/></td>
                            <td>${item.borrowCount}</td>
                            <td>${item.favoriteCount}</td>
                            <td>
                                <span class="level ${item.activeLevel == '高活跃' ? 'high' : (item.activeLevel == '中活跃' ? 'mid' : 'low')}"><c:out value="${item.activeLevel}"/></span>
                                <br><small>${item.activeScore} 分</small>
                            </td>
                            <td><a class="btn btn-default btn-xs" href="${pageContext.request.contextPath}/admin_profile_refresh.html?readerId=${item.readerId}">刷新</a></td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty profiles}"><tr><td colspan="8" class="empty">暂无画像数据</td></tr></c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="panel-box">
            <div class="panel-title">画像详情</div>
            <c:choose>
                <c:when test="${empty selected}">
                    <div class="empty">点击左侧读者，查看详细兴趣画像</div>
                </c:when>
                <c:otherwise>
                    <div class="detail">
                        <h4 style="margin-top:0;"><c:out value="${selected.readerName}"/> <small>${selected.readerId}</small></h4>
                        <div class="tag-line">
                            <strong>偏好分类：</strong><c:out value="${selected.preferredCategories}"/><br>
                            <strong>常借作者：</strong><c:out value="${selected.favoriteAuthors}"/><br>
                            <strong>最近活跃：</strong>
                            <c:choose>
                                <c:when test="${not empty selected.lastActiveTime}"><fmt:formatDate value="${selected.lastActiveTime}" pattern="yyyy-MM-dd HH:mm"/></c:when>
                                <c:otherwise>暂无</c:otherwise>
                            </c:choose>
                        </div>
                        <div class="metrics">
                            <div class="metric"><div class="name">借阅</div><div class="value">${selected.borrowCount}</div></div>
                            <div class="metric"><div class="name">收藏</div><div class="value">${selected.favoriteCount}</div></div>
                            <div class="metric"><div class="name">评分均值</div><div class="value"><fmt:formatNumber value="${selected.averageRating}" pattern="0.0"/></div></div>
                            <div class="metric"><div class="name">评论</div><div class="value">${selected.reviewCount}</div></div>
                            <div class="metric"><div class="name">搜索</div><div class="value">${selected.searchCount}</div></div>
                            <div class="metric"><div class="name">浏览</div><div class="value">${selected.viewCount}</div></div>
                        </div>

                        <div class="sub-title">偏好分类明细</div>
                        <ul class="mini-list">
                            <c:forEach items="${categoryStats}" var="item"><li><span><c:out value="${item.name}"/></span><strong>${item.value}</strong></li></c:forEach>
                            <c:if test="${empty categoryStats}"><li><span>暂无借阅分类数据</span><strong>0</strong></li></c:if>
                        </ul>

                        <div class="sub-title">常借作者明细</div>
                        <ul class="mini-list">
                            <c:forEach items="${authorStats}" var="item"><li><span><c:out value="${item.name}"/></span><strong>${item.value}</strong></li></c:forEach>
                            <c:if test="${empty authorStats}"><li><span>暂无作者数据</span><strong>0</strong></li></c:if>
                        </ul>

                        <div class="sub-title">最近行为</div>
                        <ul class="mini-list">
                            <c:forEach items="${behaviors}" var="item"><li><span><c:out value="${item.behaviorType}"/>：<c:out value="${empty item.bookName ? item.keyword : item.bookName}"/></span><small><fmt:formatDate value="${item.behaviorTime}" pattern="MM-dd HH:mm"/></small></li></c:forEach>
                            <c:if test="${empty behaviors}"><li><span>暂无行为记录</span><strong>-</strong></li></c:if>
                        </ul>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>
</body>
</html>
