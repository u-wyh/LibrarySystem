<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>图书管理</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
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
        <div class="panel-heading" style="display:flex;justify-content:space-between;align-items:center;gap:12px;flex-wrap:wrap;">
            <strong>图书列表</strong>
            <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
                <form method="post" action="querybook.html" id="searchform" style="display:flex;gap:8px;align-items:center;">
                    <input type="text" class="form-control" style="width:220px;" placeholder="输入书名/作者关键词" id="search" name="searchWord">
                    <button type="submit" class="btn btn-info">搜索</button>
                </form>
                <a href="book_add.html" class="btn btn-primary">新增图书</a>
                <form method="post" action="book_import.html" enctype="multipart/form-data" style="display:flex;gap:8px;align-items:center;">
                    <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="form-control" style="width:230px;">
                    <button type="submit" class="btn btn-success">批量导入</button>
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
