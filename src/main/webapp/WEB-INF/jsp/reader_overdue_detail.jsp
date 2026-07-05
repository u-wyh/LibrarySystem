<%-- 作用：读者超期明细。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>超期明细 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body { background:#f5f7fa; padding-top:100px; }
        .panel { border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.08); }
    </style>
</head>
<body>
<div id="header"></div>
<div class="container">
    <h2>⚠️ 超期明细</h2>
    <div class="alert alert-warning">
        您当前信用分：<strong>${credit.creditScore}</strong>（等级：${credit.creditLevel}）<br>
        请尽快归还以下图书以恢复借阅权限。每逾期 1 天产生 0.5 元滞纳金。
    </div>

    <div class="panel panel-default">
        <div class="panel-heading"><strong>当前逾期图书</strong></div>
        <table class="table table-striped">
            <thead><tr>
                <th>流水号</th><th>图书名</th><th>借出日期</th><th>逾期天数</th><th>滞纳金</th>
            </tr></thead>
            <tbody>
            <c:set var="total" value="0" />
            <c:forEach var="l" items="${overdueList}">
                <c:set var="days" value="${(now - l.lendDate.time - 30*86400000) / 86400000}" />
                <tr>
                    <td>${l.ser_num}</td>
                    <td>${l.bookName}</td>
                    <td><fmt:formatDate value="${l.lendDate}" pattern="yyyy-MM-dd"/></td>
                    <td><span class="label label-danger">${days > 0 ? days : 0} 天</span></td>
                    <td>${(days > 0 ? days : 0) * 0.5} 元</td>
                </tr>
                <c:set var="total" value="${total + (days > 0 ? days : 0) * 0.5}" />
            </c:forEach>
            <c:if test="${empty overdueList}">
                <tr><td colspan="5" class="text-center" style="color:#999;padding:20px;">无逾期图书</td></tr>
            </c:if>
            </tbody>
            <c:if test="${not empty overdueList}">
                <tfoot><tr>
                    <td colspan="4" style="text-align:right;"><strong>合计滞纳金：</strong></td>
                    <td><strong style="color:#e74c3c;">${total} 元</strong></td>
                </tr></tfoot>
            </c:if>
        </table>
    </div>
</div>
</body>
</html>
