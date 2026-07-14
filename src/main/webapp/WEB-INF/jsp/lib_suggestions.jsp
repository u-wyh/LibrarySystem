<%-- 作用：馆员端"荐购审核"列表页（实际数据版）。 --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>荐购审核 - 馆员端</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.min.js"></script>
    <style>
        body { background:#f5f7fa; padding-top:80px; }
        .panel { border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.08); }
    </style>
</head>
<body>
<%@ include file="librarian_header.jsp" %>
<div class="container" style="margin-top:40px;">
    <h2>荐购审核</h2>
    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

    <div class="row" style="margin-bottom:20px;">
        <div class="col-md-3"><div class="panel panel-warning"><div class="panel-body text-center">
            <h3>${stats.pending}</h3><div>待审核</div></div></div></div>
        <div class="col-md-3"><div class="panel panel-success"><div class="panel-body text-center">
            <h3>${stats.approved}</h3><div>已通过</div></div></div></div>
        <div class="col-md-3"><div class="panel panel-default"><div class="panel-body text-center">
            <h3>${stats.rejected}</h3><div>已驳回</div></div></div></div>
        <div class="col-md-3"><div class="panel panel-info"><div class="panel-body text-center">
            <h3>${stats.total}</h3><div>累计总数</div></div></div></div>
    </div>

    <div class="panel panel-default">
        <div class="panel-heading"><strong>全部荐购</strong></div>
        <table class="table table-striped">
            <thead><tr>
                <th>编号</th><th>推荐人</th><th>书名</th><th>作者</th><th>出版社</th><th>ISBN</th>
                <th>推荐理由</th><th>提交时间</th><th>状态</th><th>处理意见</th><th>操作</th>
            </tr></thead>
            <tbody>
            <c:forEach var="s" items="${suggestions}">
                <tr>
                    <td>${s.suggId}</td>
                    <td>${s.readerName}</td>
                    <td><strong>${s.bookName}</strong></td>
                    <td>${s.author}</td>
                    <td>${s.publisher}</td>
                    <td>${s.isbn}</td>
                    <td style="max-width:300px;">${s.reason}</td>
                    <td><fmt:formatDate value="${s.createDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${s.status == '待审核'}"><span class="label label-warning">待审核</span></c:when>
                            <c:when test="${s.status == '已通过'}"><span class="label label-success">已通过</span></c:when>
                            <c:otherwise><span class="label label-default">${s.status}</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:out value="${empty s.auditOpinion ? '-' : s.auditOpinion}"/>
                        <c:if test="${not empty s.auditorName}">
                            <br><small><c:out value="${s.auditorName}"/></small>
                        </c:if>
                    </td>
                    <td>
                        <c:if test="${s.status == '待审核'}">
                            <form method="get" action="${pageContext.request.contextPath}/lib/suggestion_approve.html" style="display:inline-block;margin-bottom:4px;">
                                <input type="hidden" name="suggId" value="${s.suggId}">
                                <input class="form-control input-sm" name="auditOpinion" maxlength="256" placeholder="处理意见" style="width:150px;display:inline-block;">
                                <button class="btn btn-xs btn-success" type="submit" onclick="return confirm('确认通过？');">通过</button>
                            </form>
                            <form method="get" action="${pageContext.request.contextPath}/lib/suggestion_reject.html" style="display:inline-block;">
                                <input type="hidden" name="suggId" value="${s.suggId}">
                                <input class="form-control input-sm" name="auditOpinion" maxlength="256" placeholder="驳回原因" style="width:150px;display:inline-block;">
                                <button class="btn btn-xs btn-default" type="submit" onclick="return confirm('确认驳回？');">驳回</button>
                            </form>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty suggestions}">
                <tr><td colspan="11" class="text-center" style="color:#999;padding:20px;">暂无荐购</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
