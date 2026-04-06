<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>读者管理</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <style>
        :root {
            --toolbar-control-height: 40px;
            --toolbar-gap: 8px;
        }

        .toolbar-heading,
        .toolbar-actions,
        .toolbar-form {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
        }

        .toolbar-heading {
            justify-content: space-between;
            gap: 12px;
        }

        .toolbar-actions,
        .toolbar-form {
            gap: var(--toolbar-gap);
        }

        .toolbar-form {
            margin: 0;
        }

        .toolbar-control,
        .toolbar-file,
        .toolbar-btn {
            box-sizing: border-box;
            width: auto;
            min-height: var(--toolbar-control-height);
            height: var(--toolbar-control-height);
            font-size: 14px;
            border-radius: 4px;
            vertical-align: middle;
        }

        .toolbar-control,
        .toolbar-file {
            padding: 8px 12px;
            border: 1px solid #ccc;
            background-color: #fff;
            color: #555;
        }

        .toolbar-file {
            width: 230px;
            padding: 0;
            overflow: hidden;
        }

        .toolbar-btn {
            display: inline-flex !important;
            align-items: center;
            justify-content: center;
            padding: 0 16px !important;
            line-height: 1.42857143 !important;
            white-space: nowrap;
        }

        .toolbar-file::file-selector-button,
        .toolbar-file::-webkit-file-upload-button {
            height: 100%;
            margin-right: 12px;
            padding: 0 14px;
            border: 0;
            border-right: 1px solid #ddd;
            background-color: #f7f7f7;
            color: #333;
            cursor: pointer;
        }
    </style>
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
        <div class="panel-heading toolbar-heading">
            <strong>读者列表</strong>
            <div class="toolbar-actions">
                <a href="reader_add.html" class="btn btn-primary toolbar-btn">新增读者</a>
                <form method="post" action="reader_import.html" enctype="multipart/form-data" class="toolbar-form">
                    <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="toolbar-file">
                    <button type="submit" class="btn btn-success toolbar-btn">批量导入</button>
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
