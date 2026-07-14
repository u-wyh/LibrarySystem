<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：读者端图书荐购页面，支持提交和查看本人荐购记录。 --%>
<html>
<head>
    <title>图书荐购</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}/reader_header.html'); });</script>
    <style>
        body { margin:0; padding-top:80px; background:#f4f7fb; color:#26384a; }
        .page-wrap { width:92%; max-width:1180px; margin:28px auto; display:grid; grid-template-columns:380px 1fr; gap:18px; align-items:start; }
        .panel-box { background:#fff; border-radius:12px; box-shadow:0 10px 28px rgba(18,33,60,.10); overflow:hidden; }
        .panel-title { margin:0; padding:17px 20px; border-bottom:1px solid #e9edf4; font-size:18px; font-weight:700; }
        .form-area { padding:18px 20px; }
        .form-control { border-radius:8px; }
        textarea.form-control { min-height:110px; resize:vertical; }
        .table { margin:0; }
        .table th { background:#f7f9fc; color:#52667a; white-space:nowrap; }
        .label { display:inline-block; min-width:56px; padding:5px 8px; }
        .reason { max-width:260px; white-space:normal; word-break:break-word; }
        .empty { padding:46px; text-align:center; color:#8a98a8; }
        @media (max-width:900px) { .page-wrap { grid-template-columns:1fr; } }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="panel-box">
        <div class="panel-title">提交图书荐购</div>
        <div class="form-area">
            <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
            <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>
            <form method="post" action="${pageContext.request.contextPath}/reader_purchase_do.html">
                <div class="form-group">
                    <label>书名 <span style="color:#e74c3c;">*</span></label>
                    <input class="form-control" name="bookName" maxlength="100" required>
                </div>
                <div class="form-group">
                    <label>作者</label>
                    <input class="form-control" name="author" maxlength="100">
                </div>
                <div class="form-group">
                    <label>出版社</label>
                    <input class="form-control" name="publisher" maxlength="100">
                </div>
                <div class="form-group">
                    <label>ISBN</label>
                    <input class="form-control" name="isbn" maxlength="32">
                </div>
                <div class="form-group">
                    <label>推荐理由 <span style="color:#e74c3c;">*</span></label>
                    <textarea class="form-control" name="reason" maxlength="1000" placeholder="例如：课程学习需要、馆藏缺少、希望补充新版教材等"></textarea>
                </div>
                <button class="btn btn-primary btn-block" type="submit">提交荐购</button>
            </form>
        </div>
    </div>

    <div class="panel-box">
        <div class="panel-title">我的荐购记录</div>
        <c:choose>
            <c:when test="${empty suggestions}">
                <div class="empty">还没有提交过荐购</div>
            </c:when>
            <c:otherwise>
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead><tr><th>编号</th><th>书名</th><th>作者</th><th>出版社</th><th>ISBN</th><th>理由</th><th>提交时间</th><th>状态</th><th>处理意见</th></tr></thead>
                        <tbody>
                        <c:forEach items="${suggestions}" var="s">
                            <tr>
                                <td>${s.suggId}</td>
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
                                <td><c:out value="${empty s.auditOpinion ? '-' : s.auditOpinion}"/></td>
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
