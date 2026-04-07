<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>读者管理</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <style>
        :root {
            --card-bg: rgba(255, 255, 255, 0.94);
            --line: #e9edf4;
            --text-main: #1f2d3d;
            --text-sub: #6b7785;
            --brand: #2d8cf0;
            --success: #23b26b;
            --warning: #f0a020;
            --danger: #e85b5b;
            --shadow: 0 16px 40px rgba(18, 33, 60, 0.12);
        }

        body {
            background-repeat: no-repeat;
            background-size: cover;
            background-attachment: fixed;
            margin: 0;
            padding-top: 80px;
            color: var(--text-main);
        }

        .page-wrap {
            width: 94%;
            margin: 26px auto 0;
        }

        .table-card {
            background: var(--card-bg);
            border-radius: 16px;
            box-shadow: var(--shadow);
            border: 1px solid rgba(255, 255, 255, 0.75);
            overflow: hidden;
        }

        .card-head {
            padding: 18px 20px;
            border-bottom: 1px solid var(--line);
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 14px;
            flex-wrap: wrap;
        }

        .card-title {
            margin: 0;
            font-size: 21px;
            font-weight: 700;
            letter-spacing: 0.2px;
        }

        .tool-group {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .tool-form {
            display: flex;
            align-items: center;
            gap: 8px;
            margin: 0;
        }

        .tool-file {
            height: 38px;
            width: 250px;
            border-radius: 10px;
            border: 1px solid #d6ddea;
            padding: 6px;
            font-size: 14px;
            outline: none;
            transition: all 0.2s ease;
            background: #fff;
        }

        .tool-file:focus {
            border-color: #8bbcf6;
            box-shadow: 0 0 0 3px rgba(45, 140, 240, 0.15);
        }

        .btn-solid {
            height: 38px;
            border-radius: 10px;
            border: none;
            color: #fff;
            font-size: 14px;
            font-weight: 600;
            padding: 0 14px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: transform 0.15s ease, box-shadow 0.15s ease, opacity 0.15s ease;
        }

        .btn-solid:hover {
            color: #fff;
            text-decoration: none;
            transform: translateY(-1px);
            opacity: 0.95;
        }

        .btn-mini {
            height: 30px;
            border-radius: 8px;
            font-size: 12px;
            padding: 0 10px;
            font-weight: 600;
        }

        .btn-brand { background: var(--brand); box-shadow: 0 6px 16px rgba(45, 140, 240, 0.28); }
        .btn-success2 { background: var(--success); box-shadow: 0 6px 16px rgba(35, 178, 107, 0.25); }
        .btn-warning2 { background: var(--warning); box-shadow: 0 6px 16px rgba(240, 160, 32, 0.25); }
        .btn-danger2 { background: var(--danger); box-shadow: 0 6px 16px rgba(232, 91, 91, 0.25); }

        .card-body-pad {
            padding: 16px 20px 20px;
        }

        .table-shell {
            border: 1px solid var(--line);
            border-radius: 12px;
            overflow: hidden;
            background: #fff;
        }

        .table-modern {
            margin: 0;
        }

        .table-modern thead tr {
            background: linear-gradient(180deg, #f8fbff 0%, #f1f7ff 100%);
        }

        .table-modern th {
            border-bottom: 1px solid var(--line) !important;
            color: #425466;
            font-size: 13px;
            font-weight: 700;
            letter-spacing: 0.3px;
            padding: 13px 12px !important;
            white-space: nowrap;
        }

        .table-modern td {
            border-top: none !important;
            border-bottom: 1px solid #f1f4f8 !important;
            padding: 12px !important;
            vertical-align: middle !important;
            color: #2f3f4f;
        }

        .table-modern tbody tr:last-child td {
            border-bottom: none !important;
        }

        .table-modern tbody tr:hover {
            background: #f8fbff;
        }

        .ops {
            display: flex;
            gap: 6px;
            flex-wrap: wrap;
        }

        .alert {
            border-radius: 10px;
            border: none;
        }
    </style>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
    </script>
</head>
<body background="static/img/u1.jpg">

<div id="header"></div>

<div class="page-wrap">
    <div class="table-card">
        <div class="card-head">
            <h3 class="card-title">读者列表</h3>
            <div class="tool-group">
                <a href="reader_add.html" class="btn-solid btn-brand">新增读者</a>
                <form method="post" action="reader_import.html" enctype="multipart/form-data" class="tool-form">
                    <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="tool-file">
                    <button type="submit" class="btn-solid btn-success2">批量导入</button>
                </form>
            </div>
        </div>

        <div class="card-body-pad">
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

            <div class="table-shell table-responsive">
                <table class="table table-modern">
                    <thead>
                    <tr>
                        <th>读者号</th>
                        <th>姓名</th>
                        <th>性别</th>
                        <th>出生日期</th>
                        <th>地址</th>
                        <th>电话</th>
                        <th>操作</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${readers}" var="reader">
                        <tr>
                            <td><c:out value="${reader.readerId}"/></td>
                            <td><c:out value="${reader.name}"/></td>
                            <td><c:out value="${reader.sex}"/></td>
                            <td><fmt:formatDate value="${reader.birth}" pattern="yyyy年MM月dd日"/></td>
                            <td><c:out value="${reader.address}"/></td>
                            <td><c:out value="${reader.phone}"/></td>
                            <td>
                                <div class="ops">
                                    <a href="reader_edit.html?readerId=<c:out value='${reader.readerId}'/>" class="btn-solid btn-warning2 btn-mini">编辑</a>
                                    <a href="reader_delete.html?readerId=<c:out value='${reader.readerId}'/>" class="btn-solid btn-danger2 btn-mini">删除</a>
                                </div>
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
