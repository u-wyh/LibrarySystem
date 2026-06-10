<%-- 作用：读者"我的预约"页面。 --%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>我的预约 - 图书管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <style>
        body { background: #f5f7fa; padding-top: 100px; }
        .panel { border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); }
        .status-pill { padding: 3px 10px; border-radius: 10px; font-size: 12px; }
        .st-queue { background: #f0ad4e; color: #fff; }
        .st-locked { background: #5bc0de; color: #fff; }
        .st-done { background: #5cb85c; color: #fff; }
        .st-cancel { background: #999; color: #fff; }
        .st-expire { background: #d9534f; color: #fff; }
        .no-reservations {
            text-align: center;
            padding: 60px 20px;
            color: #999;
        }
        .no-reservations-icon {
            font-size: 60px;
            margin-bottom: 20px;
            color: #ccc;
        }
        .continue-search-btn {
            margin-top: 20px;
        }
    </style>
</head>
<body>
<%@ include file="reader_header.jsp" %>
<div class="container">
    <h2 style="margin-bottom:24px;">📑 我的预约</h2>

    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

    <div class="panel panel-default">
        <div class="panel-heading">
            <strong>预约记录</strong>
            <a href="${pageContext.request.contextPath}/reader_books.html" class="btn btn-primary btn-sm pull-right">继续找书</a>
        </div>
        <table class="table table-striped">
            <thead>
            <tr>
                <th>预约号</th><th>图书名</th><th>排队序号</th>
                <th>预约时间</th><th>锁定到期</th><th>状态</th><th>操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="r" items="${reservations}">
                <tr>
                    <td>${r.resvId}</td>
                    <td>${r.bookName}</td>
                    <td>${r.queueNo}</td>
                    <td><fmt:formatDate value="${r.resvDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td>
                        <c:if test="${not empty r.lockExpire}">
                            <fmt:formatDate value="${r.lockExpire}" pattern="yyyy-MM-dd HH:mm"/>
                        </c:if>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${r.status == '排队中'}"><span class="status-pill st-queue">排队中</span></c:when>
                            <c:when test="${r.status == '已锁定'}"><span class="status-pill st-locked">已锁定(可取书)</span></c:when>
                            <c:when test="${r.status == '已完成'}"><span class="status-pill st-done">已完成</span></c:when>
                            <c:when test="${r.status == '已取消'}"><span class="status-pill st-cancel">已取消</span></c:when>
                            <c:when test="${r.status == '已过期'}"><span class="status-pill st-expire">已过期</span></c:when>
                        </c:choose>
                    </td>
                    <td>
                        <c:if test="${r.status == '排队中' || r.status == '已锁定'}">
                            <a href="${pageContext.request.contextPath}/reservation/cancel.html?resvId=${r.resvId}" class="btn btn-xs btn-danger"
                               onclick="return confirm('确定取消该预约？');">取消</a>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty reservations}">
                <tr>
                    <td colspan="7" class="no-reservations">
                        <div class="no-reservations-icon">📋</div>
                        <h4>暂无预约记录</h4>
                        <p>您还没有任何图书预约记录</p>
                        <a href="${pageContext.request.contextPath}/reader_books.html" class="btn btn-primary continue-search-btn">去查找图书进行预约</a>
                    </td>
                </tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
