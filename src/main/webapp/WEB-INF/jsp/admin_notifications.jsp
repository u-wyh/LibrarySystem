<%-- 作用：管理员借阅到期/逾期提醒中心。 --%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>提醒中心 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <style>
        body { background:#f5f7fa; padding-top:100px; color:#263238; }
        .summary { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:14px; margin-bottom:18px; }
        .summary-item { background:#fff; border:1px solid #e8eef3; border-radius:8px; padding:16px 18px; }
        .summary-item .label { color:#667784; font-size:13px; padding:0; }
        .summary-item .value { font-size:28px; font-weight:700; color:#1b4b72; margin-top:8px; }
        .panel { border-radius:8px; border:1px solid #e8eef3; box-shadow:none; }
        .panel-heading { background:#fff !important; font-weight:600; }
        @media (max-width: 768px) { .summary { grid-template-columns:repeat(2,minmax(0,1fr)); } }
    </style>
</head>
<body>
<%@ include file="admin_header.jsp" %>
<div class="container">
    <h2 style="margin-bottom:18px;">借阅提醒中心</h2>
    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty result}">
        <div class="alert alert-info">
            本次生成 ${result.totalCreated} 条提醒，其中即将到期 ${result.dueCreated} 条、已逾期 ${result.overdueCreated} 条。
        </div>
    </c:if>

    <div class="summary">
        <div class="summary-item"><div class="label">提醒总数</div><div class="value">${summary.total}</div></div>
        <div class="summary-item"><div class="label">即将到期</div><div class="value">${summary.dueSoon}</div></div>
        <div class="summary-item"><div class="label">逾期提醒</div><div class="value">${summary.overdue}</div></div>
        <div class="summary-item"><div class="label">已发送</div><div class="value">${summary.sent}</div></div>
    </div>

    <div class="panel panel-default">
        <div class="panel-heading">生成提醒</div>
        <div class="panel-body">
            <form class="form-inline" action="admin_notifications_generate.html" method="post">
                <div class="form-group">
                    <label>即将到期阈值</label>
                    <input class="form-control" type="number" min="1" max="30" name="dueDays" value="3">
                    <span class="help-block" style="display:inline;margin-left:8px;">天内到期的借阅记录会生成提醒；逾期记录会自动生成逾期提醒。</span>
                </div>
                <button type="submit" class="btn btn-primary" style="margin-left:10px;">立即生成</button>
            </form>
        </div>
    </div>

    <div class="panel panel-default">
        <div class="panel-heading">最近提醒</div>
        <table class="table table-striped table-hover">
            <thead>
            <tr>
                <th>读者</th>
                <th>图书</th>
                <th>类型</th>
                <th>状态</th>
                <th>应还日期</th>
                <th>创建时间</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="n" items="${notifications}">
                <tr>
                    <td>${n.readerName}</td>
                    <td>${n.bookName}</td>
                    <td>${n.noticeType}</td>
                    <td>${n.status}</td>
                    <td><fmt:formatDate value="${n.dueDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td><fmt:formatDate value="${n.createTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                </tr>
            </c:forEach>
            <c:if test="${empty notifications}">
                <tr><td colspan="6" class="text-center" style="color:#78909c;padding:28px;">暂无提醒记录</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
