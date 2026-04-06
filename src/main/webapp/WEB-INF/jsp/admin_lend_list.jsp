<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>借还日志</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
    </script>
</head>
<body background="static/img/u5.jpeg" style="background-repeat:no-repeat;background-size:100% 100%;background-attachment:fixed;margin:0;padding-top:80px;">

<div id="header"></div>

<div class="container" style="margin-top: 30px;">
    <div class="panel panel-default" style="border-radius: 10px;">
        <div class="panel-heading" style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;">
            <strong>借还日志</strong>
            <a href="${pageContext.request.contextPath}/lend_export.html" class="btn btn-success">导出借阅CSV</a>
        </div>
        <div class="panel-body">
            <c:if test="${!empty succ}">
                <div class="alert alert-success">${succ}</div>
            </c:if>
            <c:if test="${!empty error}">
                <div class="alert alert-danger">${error}</div>
            </c:if>

            <div class="table-responsive">
                <table class="table table-striped table-hover">
                    <thead>
                    <tr>
                        <th>流水号</th>
                        <th>图书号</th>
                        <th>读者号</th>
                        <th>借出日期</th>
                        <th>归还日期</th>
                        <th>删除</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${list}" var="alog">
                        <tr>
                            <td><c:out value="${alog.ser_num}"/></td>
                            <td><c:out value="${alog.bookId}"/></td>
                            <td><c:out value="${alog.readerId}"/></td>
                            <td><c:out value="${alog.lendDate}"/></td>
                            <td><c:out value="${alog.backDate}"/></td>
                            <td>
                                <c:if test="${!empty alog.backDate}">
                                    <a href="deletelend.html?serNum=<c:out value='${alog.ser_num}'/>" class="btn btn-xs btn-danger">删除</a>
                                </c:if>
                                <c:if test="${empty alog.backDate}">
                                    <span class="text-muted">不可删</span>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

</body>
</html>
