<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：读者资料展示页，显示当前读者基本信息与账户信息。 --%>
<html>
<head>
    <title>个人信息</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $("#header").load("reader_header.html");
        });
    </script>
    <style>
        body {
            background-color: #f6f9ff;
            padding-top: 80px;
            font-family: "Times New Roman", "SimSun", "宋体", serif;
        }

        .info-wrap {
            max-width: 860px;
            margin: 30px auto;
        }

        .panel {
            border-radius: 8px;
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.08);
            border: 1px solid #e5ecf6;
        }

        .panel-heading {
            border-top-left-radius: 8px;
            border-top-right-radius: 8px;
        }

        .info-table td {
            padding: 12px 14px;
            vertical-align: middle;
            font-size: 16px;
        }

        .info-label {
            width: 170px;
            color: #4c5b6b;
            background: #f9fbfe;
            font-weight: 600;
        }

        .info-value {
            color: #1f2d3d;
        }

        .panel-footer {
            background: #fff;
            border-top: 1px solid #eef3f9;
            text-align: right;
        }
    </style>
</head>
<body>
<div id="header"></div>

<div class="container info-wrap">
    <div class="panel panel-default">
        <div class="panel-heading">
            <h3 class="panel-title">个人信息</h3>
        </div>
        <div class="panel-body" style="padding:0;">
            <table class="table table-bordered info-table" style="margin-bottom:0;">
                <tr>
                    <td class="info-label">读者证号</td>
                    <td class="info-value"><c:out value="${readerinfo.readerId}"/></td>
                </tr>
                <tr>
                    <td class="info-label">姓名</td>
                    <td class="info-value"><c:out value="${readerinfo.name}"/></td>
                </tr>
                <tr>
                    <td class="info-label">性别</td>
                    <td class="info-value"><c:out value="${readerinfo.sex}"/></td>
                </tr>
                <tr>
                    <td class="info-label">读者类型</td>
                    <td class="info-value"><c:out value="${readerinfo.readerType}"/></td>
                </tr>
                <tr>
                    <td class="info-label">学号/工号</td>
                    <td class="info-value"><c:out value="${readerinfo.readerNo}"/></td>
                </tr>
                <tr>
                    <td class="info-label">出生日期</td>
                    <td class="info-value"><fmt:formatDate value="${readerinfo.birth}" pattern="yyyy-MM-dd"/></td>
                </tr>
                <tr>
                    <td class="info-label">地址</td>
                    <td class="info-value"><c:out value="${readerinfo.address}"/></td>
                </tr>
            </table>
        </div>
        <div class="panel-footer">
            <a href="reader_info_edit.html" class="btn btn-primary">修改信息</a>
        </div>
    </div>
</div>
</body>
</html>
