<%-- 作用：馆员端"预约审核"列表页（实际数据版）。 --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>预约审核 - 馆员端</title>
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
    <h2>预约审核</h2>
    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

    <div class="row" style="margin-bottom:20px;">
        <div class="col-md-2"><div class="panel panel-warning"><div class="panel-body text-center">
            <h3>${stats.queue}</h3><div>排队中</div></div></div></div>
        <div class="col-md-2"><div class="panel panel-info"><div class="panel-body text-center">
            <h3>${stats.locked}</h3><div>已锁定</div></div></div></div>
        <div class="col-md-2"><div class="panel panel-success"><div class="panel-body text-center">
            <h3>${stats.done}</h3><div>已完成</div></div></div></div>
        <div class="col-md-2"><div class="panel panel-default"><div class="panel-body text-center">
            <h3>${stats.cancelled}</h3><div>已取消</div></div></div></div>
        <div class="col-md-2"><div class="panel panel-danger"><div class="panel-body text-center">
            <h3>${stats.expired}</h3><div>已过期</div></div></div></div>
    </div>

    <div class="panel panel-default">
        <div class="panel-heading"><strong>全部预约</strong></div>
        <table class="table table-striped">
            <thead><tr>
                <th>预约号</th><th>图书</th><th>读者</th><th>学号</th>
                <th>排队序号</th><th>预约时间</th><th>锁定到期</th>
                <th>状态</th><th>操作</th>
            </tr></thead>
            <tbody>
            <c:forEach var="r" items="${reservations}">
                <tr>
                    <td>${r.resvId}</td>
                    <td>${r.bookName}</td>
                    <td>${r.readerName}</td>
                    <td>${r.readerNo}</td>
                    <td>${r.queueNo}</td>
                    <td><fmt:formatDate value="${r.resvDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td>
                        <c:if test="${not empty r.lockExpire}">
                            <fmt:formatDate value="${r.lockExpire}" pattern="yyyy-MM-dd HH:mm"/>
                        </c:if>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${r.status == '排队中'}"><span class="label label-warning">排队中</span></c:when>
                            <c:when test="${r.status == '已锁定'}"><span class="label label-info">已锁定</span></c:when>
                            <c:when test="${r.status == '已完成'}"><span class="label label-success">已完成</span></c:when>
                            <c:when test="${r.status == '已取消'}"><span class="label label-default">已取消</span></c:when>
                            <c:when test="${r.status == '已过期'}"><span class="label label-danger">已过期</span></c:when>
                        </c:choose>
                    </td>
                    <td>
                        <c:if test="${r.status == '已锁定'}">
                            <a href="${pageContext.request.contextPath}/lib/pickup_confirm.html?resvId=${r.resvId}" class="btn btn-xs btn-success"
                               onclick="return confirm('确认该读者已到馆取书？');">确认取书</a>
                        </c:if>
                        <c:if test="${r.status == '排队中' || r.status == '已锁定'}">
                            <a href="${pageContext.request.contextPath}/lib/reservation_cancel.html?resvId=${r.resvId}" class="btn btn-xs btn-default"
                               onclick="return confirm('确认取消该预约？');">取消</a>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty reservations}">
                <tr><td colspan="9" class="text-center" style="color:#999;padding:20px;">暂无预约</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
