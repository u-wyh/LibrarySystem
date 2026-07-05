<%-- 作用：读者借阅历史多维查询。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>借阅历史 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body { background:#f5f7fa; padding-top:100px; }
        .panel { border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.08); }
        .filter-row { display:flex; gap:10px; flex-wrap:wrap; }
        .filter-row > * { flex: 1; min-width: 140px; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="container">
    <h2>📖 我的借阅历史</h2>
    <div class="panel panel-default">
        <div class="panel-heading"><strong>筛选条件</strong></div>
        <div class="panel-body">
            <form class="filter-row" method="get" action="myLendHistory.html">
                <input class="form-control" name="keyword" placeholder="书名/作者/ISBN/出版社/流水号" value="${keyword}">
                <input class="form-control" type="date" name="startDate" value="${startDate}">
                <input class="form-control" type="date" name="endDate" value="${endDate}">
                <select class="form-control" name="status">
                    <option value="all" ${status == 'all' ? 'selected' : ''}>全部状态</option>
                    <option value="borrowed" ${status == 'borrowed' ? 'selected' : ''}>借出未还</option>
                    <option value="returned" ${status == 'returned' ? 'selected' : ''}>已归还</option>
                    <option value="overdue" ${status == 'overdue' ? 'selected' : ''}>逾期</option>
                </select>
                <button class="btn btn-primary" type="submit">查询</button>
                <a class="btn btn-success" href="myLendHistoryExport.html?keyword=${keyword}&startDate=${startDate}&endDate=${endDate}&status=${status}">导出Excel</a>
            </form>
        </div>
    </div>

    <div class="panel panel-default">
        <div class="panel-heading"><strong>查询结果（${lends.size()} 条）</strong></div>
        <table class="table table-striped">
            <thead><tr>
                <th>流水号</th><th>图书名</th><th>借出日期</th><th>归还日期</th><th>状态</th>
            </tr></thead>
            <tbody>
            <c:forEach var="l" items="${lends}">
                <tr>
                    <td>${l.ser_num}</td>
                    <td>${l.bookName}</td>
                    <td><fmt:formatDate value="${l.lendDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td><fmt:formatDate value="${l.backDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${l.backDate != null}"><span class="label label-success">已归还</span></c:when>
                            <c:when test="${l.lendDate != null && (l.lendDate.time + 30*86400000) < nowMillis}">
                                <span class="label label-danger">逾期未还</span>
                            </c:when>
                            <c:otherwise><span class="label label-warning">借出中</span></c:otherwise>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty lends}">
                <tr><td colspan="5" class="text-center" style="color:#999;padding:20px;">无符合条件的记录</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
