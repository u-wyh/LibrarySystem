<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：读者行为分析页面，展示行为汇总、活跃读者与最近行为。 --%>
<html>
<head>
    <title>读者行为分析</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}/admin_header.html'); });</script>
    <style>
        body { margin:0; padding-top:80px; background:#f4f8ff; color:#26384a; }
        .page-wrap { width:94%; max-width:1300px; margin:26px auto; }
        .toolbar, .panel-card { background:#fff; border-radius:14px; box-shadow:0 10px 28px rgba(18,33,60,.10); }
        .toolbar { padding:18px 22px; margin-bottom:18px; display:flex; justify-content:space-between; align-items:center; gap:16px; }
        .toolbar h3 { margin:0; }
        .filter-form { display:flex; gap:8px; }
        .summary-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(150px,1fr)); gap:14px; margin-bottom:18px; }
        .metric { background:#fff; border-radius:12px; padding:18px; box-shadow:0 8px 22px rgba(18,33,60,.08); border-left:4px solid #4d94ff; }
        .metric .name { color:#6b7d90; }
        .metric .value { font-size:28px; font-weight:700; margin-top:6px; }
        .two-columns { display:grid; grid-template-columns:1fr 2fr; gap:18px; }
        .panel-card { overflow:hidden; }
        .panel-title { padding:16px 20px; margin:0; border-bottom:1px solid #e9edf4; font-size:18px; font-weight:700; }
        .table { margin:0; }
        .table th { background:#f7f9fc; }
        .behavior-tag { display:inline-block; padding:3px 8px; border-radius:10px; background:#edf4fb; color:#3776b8; font-size:12px; }
        @media (max-width:900px) { .two-columns { grid-template-columns:1fr; } .toolbar { align-items:flex-start; flex-direction:column; } }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="toolbar">
        <h3>读者行为分析</h3>
        <form class="filter-form" method="get" action="${pageContext.request.contextPath}/behavior">
            <input class="form-control" type="number" name="readerId" value="${readerId}" placeholder="按读者编号筛选">
            <button class="btn btn-primary" type="submit">查询</button>
            <a class="btn btn-default" href="${pageContext.request.contextPath}/behavior">重置</a>
        </form>
    </div>
    <div class="summary-grid">
        <c:forEach items="${summary}" var="item">
            <div class="metric"><div class="name"><c:out value="${item.behaviorType}"/></div><div class="value">${item.behaviorCount}</div><small>${item.readerCount} 位读者</small></div>
        </c:forEach>
        <c:if test="${empty summary}"><div class="metric"><div class="name">暂无行为数据</div><div class="value">0</div></div></c:if>
    </div>
    <div class="two-columns">
        <div class="panel-card">
            <div class="panel-title">活跃读者</div>
            <table class="table table-hover"><thead><tr><th>读者</th><th>行为数</th><th>关联图书</th></tr></thead><tbody>
            <c:forEach items="${topReaders}" var="item"><tr><td><a href="${pageContext.request.contextPath}/behavior?readerId=${item.readerId}"><c:out value="${item.readerName}"/></a><br><small>${item.readerId}</small></td><td>${item.behaviorCount}</td><td>${item.bookCount}</td></tr></c:forEach>
            <c:if test="${empty topReaders}"><tr><td colspan="3" class="text-center text-muted">暂无数据</td></tr></c:if>
            </tbody></table>
        </div>
        <div class="panel-card">
            <div class="panel-title">最近行为</div>
            <div class="table-responsive"><table class="table table-hover"><thead><tr><th>时间</th><th>读者</th><th>类型</th><th>图书/搜索词</th></tr></thead><tbody>
            <c:forEach items="${behaviors}" var="item"><tr>
                <td><fmt:formatDate value="${item.behaviorTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
                <td><c:out value="${item.readerName}"/>（${item.readerId}）</td>
                <td><span class="behavior-tag"><c:out value="${item.behaviorType}"/></span></td>
                <td><c:choose><c:when test="${not empty item.bookName}"><c:out value="${item.bookName}"/></c:when><c:when test="${not empty item.keyword}"><c:out value="${item.keyword}"/></c:when><c:otherwise>-</c:otherwise></c:choose></td>
            </tr></c:forEach>
            <c:if test="${empty behaviors}"><tr><td colspan="4" class="text-center text-muted">暂无数据</td></tr></c:if>
            </tbody></table></div>
        </div>
    </div>
</div>
</body>
</html>
