<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：管理员端图书荐购处理页面。 --%>
<html>
<head>
    <title>荐购处理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}/admin_header.html'); });</script>
    <style>
        body { margin:0; padding-top:80px; background:#f4f7fb; color:#26384a; }
        .page-wrap { width:94%; max-width:1320px; margin:26px auto; }
        .summary { display:grid; grid-template-columns:repeat(4, 1fr); gap:14px; margin-bottom:18px; }
        .metric, .panel-box { background:#fff; border-radius:12px; box-shadow:0 10px 28px rgba(18,33,60,.10); }
        .metric { padding:18px; border-left:4px solid #4d94ff; }
        .metric .name { color:#6b7d90; }
        .metric .value { font-size:28px; font-weight:700; margin-top:4px; }
        .panel-box { overflow:hidden; }
        .panel-title { margin:0; padding:17px 20px; border-bottom:1px solid #e9edf4; font-size:18px; font-weight:700; }
        .notice { margin:0 0 16px; }
        .table { margin:0; }
        .table th { background:#f7f9fc; color:#52667a; white-space:nowrap; }
        .reason { max-width:280px; white-space:normal; word-break:break-word; }
        .audit-form { display:flex; gap:6px; min-width:310px; }
        .audit-form input { min-width:150px; }
        .empty { padding:46px; text-align:center; color:#8a98a8; }
        @media (max-width:900px) { .summary { grid-template-columns:repeat(2, 1fr); } .audit-form { flex-direction:column; } }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <h3 style="margin:0 0 18px;">荐购处理</h3>
    <c:if test="${not empty succ}"><div class="alert alert-success notice">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger notice">${error}</div></c:if>
    <div class="summary">
        <div class="metric"><div class="name">待处理</div><div class="value">${stats.pending}</div></div>
        <div class="metric"><div class="name">已通过</div><div class="value">${stats.approved}</div></div>
        <div class="metric"><div class="name">已驳回</div><div class="value">${stats.rejected}</div></div>
        <div class="metric"><div class="name">累计总数</div><div class="value">${stats.total}</div></div>
    </div>
    <div class="panel-box">
        <div class="panel-title">全部荐购申请</div>
        <c:choose>
            <c:when test="${empty suggestions}">
                <div class="empty">暂无荐购申请</div>
            </c:when>
            <c:otherwise>
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead><tr><th>编号</th><th>读者</th><th>书名</th><th>作者</th><th>出版社</th><th>ISBN</th><th>理由</th><th>提交时间</th><th>状态</th><th>处理信息</th><th>操作</th></tr></thead>
                        <tbody>
                        <c:forEach items="${suggestions}" var="s">
                            <tr>
                                <td>${s.suggId}</td>
                                <td><c:out value="${s.readerName}"/> <small>${s.readerId}</small></td>
                                <td><strong><c:out value="${s.bookName}"/></strong></td>
                                <td><c:out value="${empty s.author ? '-' : s.author}"/></td>
                                <td><c:out value="${empty s.publisher ? '-' : s.publisher}"/></td>
                                <td><c:out value="${empty s.isbn ? '-' : s.isbn}"/></td>
                                <td class="reason"><c:out value="${empty s.reason ? '-' : s.reason}"/></td>
                                <td><fmt:formatDate value="${s.createDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.status == '待审核'}"><span class="label label-warning">待审核</span></c:when>
                                        <c:when test="${s.status == '已通过'}"><span class="label label-success">已通过</span></c:when>
                                        <c:otherwise><span class="label label-default">已驳回</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:out value="${empty s.auditOpinion ? '-' : s.auditOpinion}"/>
                                    <c:if test="${not empty s.auditorName}">
                                        <br><small><c:out value="${s.auditorName}"/> / <fmt:formatDate value="${s.auditDate}" pattern="MM-dd HH:mm"/></small>
                                    </c:if>
                                </td>
                                <td>
                                    <c:if test="${s.status == '待审核'}">
                                        <form class="audit-form" method="post" action="${pageContext.request.contextPath}/admin_suggestion_audit.html">
                                            <input type="hidden" name="suggId" value="${s.suggId}">
                                            <input class="form-control input-sm" name="auditOpinion" maxlength="256" placeholder="处理意见">
                                            <button class="btn btn-success btn-sm" name="status" value="已通过" type="submit">通过</button>
                                            <button class="btn btn-default btn-sm" name="status" value="已驳回" type="submit">驳回</button>
                                        </form>
                                    </c:if>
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
