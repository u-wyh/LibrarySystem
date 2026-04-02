<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <title>全部图书信息</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('reader_header.html');
        })
    </script>
</head>
<body background="static/img/background1.png" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<div id="header"></div>

<style>
    .modern-container {
        width: 90%;
        margin: 0 auto;
        padding-top: 80px;
    }
    .page-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 30px;
        padding: 20px;
        background: rgba(255, 255, 255, 0.95);
        border-radius: 12px;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
    }
    .page-title {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 28px;
        font-weight: 600;
        color: #333;
        margin: 0;
    }
    .search-box {
        display: flex;
        align-items: center;
        gap: 10px;
    }
    .search-input {
        position: relative;
    }
    .search-input input {
        padding: 10px 40px 10px 15px;
        border: 1px solid #e0e0e0;
        border-radius: 8px;
        font-size: 14px;
        width: 280px;
        transition: all 0.3s ease;
    }
    .search-input input:focus {
        outline: none;
        border-color: #25c6fc;
        box-shadow: 0 0 0 3px rgba(37, 198, 252, 0.1);
    }
    .search-icon {
        position: absolute;
        left: 12px;
        top: 50%;
        transform: translateY(-50%);
        color: #999;
        font-size: 16px;
    }
    .search-btn {
        padding: 10px 20px;
        background: #25c6fc;
        border: none;
        border-radius: 8px;
        color: white;
        font-size: 14px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.3s ease;
    }
    .search-btn:hover {
        background: #1aa0d6;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(37, 198, 252, 0.3);
    }
    .table-container {
        background: rgba(255, 255, 255, 0.95);
        border-radius: 12px;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
        overflow: hidden;
    }
    .modern-table {
        width: 100%;
        border-collapse: separate;
        border-spacing: 0;
    }
    .modern-table thead {
        background: #f8f9fa;
    }
    .modern-table th {
        padding: 16px 12px;
        text-align: left;
        font-weight: 600;
        color: #333;
        border-bottom: 2px solid #e9ecef;
        font-size: 16px;
        letter-spacing: 0.5px;
    }
    .modern-table td {
        padding: 18px 12px;
        border-bottom: 1px solid #e9ecef;
        font-size: 16px;
        color: #555;
    }
    .modern-table tbody tr:hover {
        background: rgba(37, 198, 252, 0.05);
    }
    .action-link {
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 14px;
        font-weight: 500;
        text-decoration: none;
        transition: all 0.3s ease;
        display: inline-block;
    }
    .action-detail {
        color: #25c6fc;
        background: rgba(37, 198, 252, 0.1);
    }
    .action-detail:hover {
        background: rgba(37, 198, 252, 0.15);
        color: #1aa0d6;
    }
    .action-lend {
        color: #155724;
        background: rgba(40, 167, 69, 0.1);
    }
    .action-lend:hover {
        background: rgba(40, 167, 69, 0.15);
        color: #0b461a;
    }
    .action-return {
        color: #dc3545;
        background: rgba(220, 53, 69, 0.1);
    }
    .action-return:hover {
        background: rgba(220, 53, 69, 0.15);
        color: #c82333;
    }
    .action-disabled {
        color: #999;
        background: rgba(153, 153, 153, 0.1);
        cursor: not-allowed;
    }
    .pagination-container {
        padding: 20px;
        text-align: center;
    }
    .alert {
        border-radius: 8px;
        border: none;
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
    }
    .alert-success {
        background: rgba(40, 167, 69, 0.1);
        color: #155724;
    }
    .alert-danger {
        background: rgba(220, 53, 69, 0.1);
        color: #721c24;
    }
</style>

<div class="modern-container">
    <div class="page-header">
        <h1 class="page-title">全部图书</h1>
        <div class="search-box">
            <form method="post" action="reader_querybook_do.html" id="searchform" style="display: flex; align-items: center;">
                <div class="search-input">
                    <input type="text" placeholder="输入图书名" id="search" name="searchWord">
                </div>
                <button type="submit" class="search-btn">搜索</button>
            </form>
        </div>
    </div>

    <script>
        $("#searchform").submit(function () {
            var val = $("#search").val();
            if (val == '') {
                alert("请输入关键字");
                return false;
            }
        })
    </script>

    <c:if test="${!empty succ}">
        <div class="alert alert-success alert-dismissable" style="margin-bottom: 20px;">
            <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
            ${succ}
        </div>
    </c:if>
    <c:if test="${!empty error}">
        <div class="alert alert-danger alert-dismissable" style="margin-bottom: 20px;">
            <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
            ${error}
        </div>
    </c:if>

    <div class="table-container">
        <table class="modern-table">
            <thead>
            <tr>
                <th>书名</th>
                <th>作者</th>
                <th>出版社</th>
                <th>ISBN</th>
                <th>价格</th>
                <th>剩余数量</th>
                <th>借还</th>
                <th>详情</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${books}" var="book">
                <tr>
                    <td><c:out value="${book.name}"></c:out></td>
                    <td><c:out value="${book.author}"></c:out></td>
                    <td><c:out value="${book.publish}"></c:out></td>
                    <td><c:out value="${book.isbn}"></c:out></td>
                    <td><c:out value="${book.price}"></c:out></td>
                    <td><c:out value="${book.number}"></c:out></td>

                    <c:set var="flag" value="false"/>
                    <c:forEach var="lend" items="${myLendList}">
                        <c:if test="${lend eq book.bookId}">
                            <c:set var="flag" value="true"/>
                        </c:if>
                    </c:forEach>
                    <c:if test="${flag}">
                        <td>
                            <a href="returnbook.html?bookId=<c:out value="${book.bookId}"></c:out>" class="action-link action-return">归还</a>
                        </td>
                    </c:if>
                    <c:if test="${not flag}">
                        <c:if test="${book.number>0}">
                            <td>
                                <a href="lendbook.html?bookId=<c:out value="${book.bookId}"></c:out>" class="action-link action-lend">借阅</a>
                            </td>
                        </c:if>
                        <c:if test="${book.number==0}">
                            <td>
                                <span class="action-link action-disabled">已空</span>
                            </td>
                        </c:if>
                    </c:if>
                    <td>
                        <a href="reader_book_detail.html?bookId=<c:out value="${book.bookId}"></c:out>" class="action-link action-detail">详情</a>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
