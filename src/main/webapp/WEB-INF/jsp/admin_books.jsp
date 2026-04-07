<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>图书管理</title>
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

        .toolbar-control {
            width: 220px;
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
<body background="static/img/book1.jpg" style="background-repeat:no-repeat;background-size:100% 100%;background-attachment:fixed;margin:0;padding-top:80px;">

<div id="header"></div>

<div class="container" style="margin-top: 30px;">
    <div class="panel panel-default" style="border-radius: 10px;">
        <div class="panel-heading toolbar-heading">
            <strong>图书列表</strong>
            <div class="toolbar-actions">
                <form method="post" action="querybook.html" id="searchform" class="toolbar-form">
                    <input type="text" class="toolbar-control" placeholder="输入书名/作者关键词" id="search" name="searchWord">
                    <button type="submit" class="btn btn-info toolbar-btn">搜索</button>
                </form>
                <a href="book_add.html" class="btn btn-primary toolbar-btn">新增图书</a>
                <form method="post" action="book_import.html" enctype="multipart/form-data" class="toolbar-form">
                    <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="toolbar-file">
                    <button type="submit" class="btn btn-success toolbar-btn">批量导入</button>
                </form>
            </div>
        </div>
        <div class="panel-body">
            <p class="text-muted" style="margin-top:0;">
                导入列顺序：`name,author,publish,isbn,introduction,language,price,pubDate(yyyy-MM-dd),classId,number`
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
                        <th>书名</th>
                        <th>作者</th>
                        <th>出版社</th>
                        <th>ISBN</th>
                        <th>价格</th>
                        <th>库存</th>
                        <th>详情</th>
                        <th>编辑</th>
                        <th>删除</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${books}" var="book">
                        <tr>
                            <td><c:out value="${book.name}"/></td>
                            <td><c:out value="${book.author}"/></td>
                            <td><c:out value="${book.publish}"/></td>
                            <td><c:out value="${book.isbn}"/></td>
                            <td><c:out value="${book.price}"/></td>
                            <td><c:out value="${book.number}"/></td>
                            <td><a href="admin_book_detail.html?bookId=<c:out value='${book.bookId}'/>" class="btn btn-xs btn-info">详情</a></td>
                            <td><a href="updatebook.html?bookId=<c:out value='${book.bookId}'/>" class="btn btn-xs btn-warning">编辑</a></td>
                            <td><a href="deletebook.html?bookId=<c:out value='${book.bookId}'/>" class="btn btn-xs btn-danger">删除</a></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script>
    $("#searchform").submit(function () {
        if ($("#search").val().trim() === "") {
            alert("请输入关键字");
            return false;
        }
        return true;
    });
</script>
</body>
</html>
