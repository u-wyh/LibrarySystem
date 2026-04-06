<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>读者管理</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
    </script>
</head>
<body background="static/img/u1.jpg" style="background-repeat:no-repeat;background-size:100% 100%;background-attachment:fixed;margin:0;padding-top:80px;">

<div id="header"></div>

<div class="container" style="margin-top: 30px;">
    <div class="panel panel-default" style="border-radius: 10px;">
        <div class="panel-heading" style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;">
            <strong>读者列表</strong>
            <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
                <a href="reader_add.html" class="btn btn-primary">新增读者</a>
                <form method="post" action="reader_import.html" enctype="multipart/form-data" style="display:flex;gap:8px;align-items:center;">
                    <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="form-control" style="width:230px;">
                    <button type="submit" class="btn btn-success">批量导入</button>
                </form>
            </div>
        </div>
        <div class="panel-body">
            <p class="text-muted" style="margin-top:0;">
                导入列顺序：`name,sex,birth(yyyy-MM-dd),address,phone,password`
            </p>

            <c:if test="${!empty succ}">
                <div class="alert alert-success">${succ}</div>
            </c:if>
            <c:if test="${!empty error}">
                <div class="alert alert-danger">${error}</div>
            </c:if>
            <c:if test="${!empty errorDetail}">
                <div class="alert alert-warning">
                    <strong>导入错误明细：</strong>
                    <c:forEach items="${errorDetail}" var="err">
                        <div>${err}</div>
                    </c:forEach>
                </div>
            </c:if>

            <div class="table-responsive">
                <table class="table table-striped table-hover">
                    <thead>
                    <tr>
                        <th>读者号</th>
                        <th>姓名</th>
                        <th>性别</th>
                        <th>生日</th>
                        <th>地址</th>
                        <th>电话</th>
                        <th>编辑</th>
                        <th>删除</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${readers}" var="reader">
                        <tr>
                            <td><c:out value="${reader.readerId}"/></td>
                            <td><c:out value="${reader.name}"/></td>
                            <td><c:out value="${reader.sex}"/></td>
                            <td><c:out value="${reader.birth}"/></td>
                            <td><c:out value="${reader.address}"/></td>
                            <td><c:out value="${reader.phone}"/></td>
                            <td><a href="reader_edit.html?readerId=<c:out value='${reader.readerId}'/>" class="btn btn-xs btn-warning">编辑</a></td>
                            <td><a href="reader_delete.html?readerId=<c:out value='${reader.readerId}'/>" class="btn btn-xs btn-danger">删除</a></td>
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
