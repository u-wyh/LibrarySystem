<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>注册白名单管理</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
    </script>
</head>
<body background="static/img/u2.jpg" style="background-repeat:no-repeat;background-size:100% 100%;background-attachment:fixed;margin:0;padding-top:80px;">

<div id="header"></div>

<div class="container" style="margin-top: 30px;">
    <div class="panel panel-default" style="border-radius: 10px;">
        <div class="panel-heading" style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;">
            <strong>注册白名单管理</strong>
            <div style="display:flex;gap:10px;align-items:center;flex-wrap:wrap;">
                <span class="label label-success" style="font-size: 13px;">可注册: ${availableCount}</span>
                <span class="label label-default" style="font-size: 13px;">已使用: ${usedCount}</span>
                <a href="register_qualification_export.html" class="btn btn-success btn-sm">导出CSV</a>
            </div>
        </div>
        <div class="panel-body">

            <div class="row" style="margin-bottom: 15px;">
                <div class="col-md-6">
                    <form action="register_qualification_add.html" method="post" class="form-inline">
                        <div class="form-group">
                            <label for="name">姓名</label>
                            <input type="text" class="form-control" id="name" name="name" placeholder="姓名" required>
                        </div>
                        <div class="form-group" style="margin-left: 8px;">
                            <label for="phone">手机号</label>
                            <input type="text" class="form-control" id="phone" name="phone" placeholder="手机号" required>
                        </div>
                        <button type="submit" class="btn btn-primary" style="margin-left: 8px;">添加白名单</button>
                    </form>
                </div>
                <div class="col-md-6 text-right">
                    <form action="register_qualification_import.html" method="post" enctype="multipart/form-data" class="form-inline" style="display:inline-block;">
                        <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="form-control" style="width:230px;">
                        <button type="submit" class="btn btn-info">导入</button>
                    </form>
                </div>
            </div>

            <p class="text-muted">
                导入列顺序：`name,phone,status(0可注册/1已使用)`，`status` 可省略，默认 `0`。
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
                        <th>ID</th>
                        <th>姓名</th>
                        <th>手机号</th>
                        <th>状态</th>
                        <th>创建时间</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${list}" var="item">
                        <tr>
                            <td><c:out value="${item.id}"/></td>
                            <td><c:out value="${item.name}"/></td>
                            <td><c:out value="${item.phone}"/></td>
                            <td>
                                <c:if test="${item.status == 0}">
                                    <span class="label label-success">可注册</span>
                                </c:if>
                                <c:if test="${item.status == 1}">
                                    <span class="label label-default">已使用</span>
                                </c:if>
                            </td>
                            <td><c:out value="${item.createTime}"/></td>
                            <td>
                                <a href="register_qualification_delete.html?id=<c:out value='${item.id}'/>" class="btn btn-xs btn-danger">删除</a>
                                <c:if test="${item.status == 1}">
                                    <a href="register_qualification_enable.html?id=<c:out value='${item.id}'/>" class="btn btn-xs btn-warning">设为可注册</a>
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
