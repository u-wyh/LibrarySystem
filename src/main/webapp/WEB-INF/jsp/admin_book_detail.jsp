<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 作用：管理员图书详情页，用于查看单本图书完整信息并进行核对。 --%>
<html>
<head>
    <title>《 ${detail.name}》</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        })
    </script>
</head>
<body background="../../static/img/book2.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">
<div id="header" style="padding-bottom: 80px"></div>

<div class="col-xs-6 col-md-offset-3">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">《 ${detail.name}》</h3>
        </div>
        <div class="panel-body">
            <table class="table table-hover">
                <tbody>
                <tr>
                    <th width="15%">书名</th>
                    <td>${detail.name}</td>
                </tr>
                <tr>
                    <th>作者</th>
                    <td>${detail.author}</td>
                </tr>
                <tr>
                    <th>出版社</th>
                    <td>${detail.publish}</td>
                </tr>
                <tr>
                    <th>ISBN</th>
                    <td>${detail.isbn}</td>
                </tr>
                <tr>
                    <th>简介</th>
                    <td>${detail.introduction}</td>
                </tr>
                <tr>
                    <th>语言</th>
                    <td>${detail.language}</td>
                </tr>
                <tr>
                    <th>价格</th>
                    <td>${detail.price}</td>
                </tr>
                <tr>
                    <th>出版日期</th>
                    <td>${detail.pubdate}</td>
                </tr>
                <tr>
                    <th>分类号</th>
                    <td>${detail.classId}</td>
                </tr>
                <tr>
                    <th>状态</th>
                    <td>
                        <c:choose>
                            <c:when test="${detail.status == '在馆'}"><span style="color:green;font-weight:bold;">${detail.status}</span></c:when>
                            <c:when test="${detail.status == '全部借出'}"><span style="color:red;font-weight:bold;">${detail.status}</span></c:when>
                            <c:otherwise>${detail.status}</c:otherwise>
                        </c:choose>
                    </td>
                </tr>
                <tr>
                    <th>馆藏位置</th>
                    <td>${detail.location}</td>
                </tr>
                <tr>
                    <th>书架编号</th>
                    <td>${detail.shelfNo}</td>
                </tr>
                <tr>
                    <th>可借数量</th>
                    <td>${detail.number}</td>
                </tr>
                <tr>
                    <th>总库存</th>
                    <td>${detail.totalStock}</td>
                </tr>
                </tbody>
            </table>
        </div>
    </div>

</div>

</body>
</html>
