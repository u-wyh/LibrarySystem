<%-- 作用：馆员端逾期催还看板（实际数据版）。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>逾期催还看板 - 馆员端</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <style>
        body { background:#f5f7fa; padding-top:80px; }
        .panel { border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.08); }
    </style>
</head>
<body>
<%@ include file="librarian_header.jsp" %>
<div class="container" style="margin-top:40px;">
    <h2>⏰ 逾期催还看板
        <a href="lib/overdue_export.html" class="btn btn-success btn-sm pull-right">导出 Excel</a>
    </h2>
    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

    <div class="panel panel-default">
        <div class="panel-heading"><strong>全馆逾期图书（共 ${overdueList.size()} 条）</strong></div>
        <table class="table table-striped">
            <thead><tr>
                <th>借阅流水号</th><th>读者</th><th>学号</th><th>图书</th>
                <th>借出日期</th><th>逾期天数</th><th>滞纳金(元)</th><th>操作</th>
            </tr></thead>
            <tbody>
            <c:forEach var="l" items="${overdueList}">
                <tr>
                    <td>${l.ser_num}</td>
                    <td>${l.readerName}</td>
                    <td>${l.readerId}</td>
                    <td>${l.bookName}</td>
                    <td><fmt:formatDate value="${l.lendDate}" pattern="yyyy-MM-dd"/></td>
                    <td>
                        <c:set var="days" value="${(now - l.lendDate.time - 30*86400000) / 86400000}" />
                        <span class="label label-danger">${days > 0 ? days : 0} 天</span>
                    </td>
                    <td>
                        <c:set var="d" value="${days > 0 ? days : 0}" />
                        ${d * 0.5}
                    </td>
                    <td>
                        <a href="lib/send_reminder.html?lendSerNum=${l.ser_num}" class="btn btn-xs btn-primary"
                           onclick="return confirm('发送催还通知给 ${l.readerName}？');">一键催还</a>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty overdueList}">
                <tr><td colspan="8" class="text-center" style="color:#999;padding:20px;">🎉 当前无逾期图书</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
