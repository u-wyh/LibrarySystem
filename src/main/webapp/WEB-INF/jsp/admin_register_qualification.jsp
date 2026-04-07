<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>注册白名单管理</title>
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
            --muted: #8c98a5;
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

        .head-right {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .counter-pill {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 28px;
            padding: 0 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
        }

        .counter-available {
            background: #ecfff3;
            color: #1f8f52;
            border: 1px solid #c6f2d9;
        }

        .counter-used {
            background: #f4f6f8;
            color: #66707a;
            border: 1px solid #e0e6ed;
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

        .tool-row {
            display: grid;
            grid-template-columns: 1fr auto;
            gap: 12px;
            margin-bottom: 14px;
        }

        .tool-form-inline {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }

        .tool-input,
        .tool-file {
            height: 38px;
            border-radius: 10px;
            border: 1px solid #d6ddea;
            padding: 0 12px;
            font-size: 14px;
            outline: none;
            transition: all 0.2s ease;
            background: #fff;
            width: 180px;
        }

        .tool-file {
            width: 240px;
            padding: 6px;
        }

        .tool-input:focus,
        .tool-file:focus {
            border-color: #8bbcf6;
            box-shadow: 0 0 0 3px rgba(45, 140, 240, 0.15);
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

        .status-pill {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 24px;
            padding: 0 8px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
        }

        .status-available {
            background: #ecfff3;
            color: #1f8f52;
        }

        .status-used {
            background: #f4f6f8;
            color: var(--muted);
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

        @media (max-width: 992px) {
            .tool-row {
                grid-template-columns: 1fr;
            }
        }
    </style>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
    </script>
</head>
<body background="static/img/u2.jpg">

<div id="header"></div>

<div class="page-wrap">
    <div class="table-card">
        <div class="card-head">
            <h3 class="card-title">注册白名单管理</h3>
            <div class="head-right">
                <span class="counter-pill counter-available">可注册 ${availableCount}</span>
                <span class="counter-pill counter-used">已使用 ${usedCount}</span>
                <a href="register_qualification_export.html" class="btn-solid btn-success2">导出 CSV</a>
            </div>
        </div>

        <div class="card-body-pad">
            <div class="tool-row">
                <form action="register_qualification_add.html" method="post" class="tool-form-inline">
                    <input type="text" class="tool-input" id="name" name="name" placeholder="姓名" required>
                    <input type="text" class="tool-input" id="phone" name="phone" placeholder="手机号" required>
                    <button type="submit" class="btn-solid btn-brand">添加白名单</button>
                </form>

                <form action="register_qualification_import.html" method="post" enctype="multipart/form-data" class="tool-form-inline" style="justify-content:flex-end;">
                    <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="tool-file">
                    <button type="submit" class="btn-solid btn-success2">导入</button>
                </form>
            </div>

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
                                    <span class="status-pill status-available">可注册</span>
                                </c:if>
                                <c:if test="${item.status == 1}">
                                    <span class="status-pill status-used">已使用</span>
                                </c:if>
                            </td>
                            <td><c:out value="${item.createTime}"/></td>
                            <td>
                                <div class="ops">
                                    <a href="register_qualification_delete.html?id=<c:out value='${item.id}'/>" class="btn-solid btn-danger2 btn-mini">删除</a>
                                    <c:if test="${item.status == 1}">
                                        <a href="register_qualification_enable.html?id=<c:out value='${item.id}'/>" class="btn-solid btn-warning2 btn-mini">设为可注册</a>
                                    </c:if>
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
