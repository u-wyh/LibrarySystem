<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>借还记录</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <style>
        :root {
            --card-bg: rgba(255, 255, 255, 0.94);
            --line: #e9edf4;
            --text-main: #1f2d3d;
            --success: #23b26b;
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
            width: 100%;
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

        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 600;
            letter-spacing: 0.3px;
        }

        .status-unreturned {
            background: rgba(220, 53, 69, 0.15);
            color: #dc3545;
            border: 1px solid rgba(220, 53, 69, 0.3);
        }

        .status-returned {
            background: rgba(40, 167, 69, 0.15);
            color: #28a745;
            border: 1px solid rgba(40, 167, 69, 0.3);
        }

        .alert {
            border-radius: 10px;
            border: none;
        }
    </style>
    <script>
        $(function () {
            $('#header').load('reader_header.html');
        });
    </script>
</head>
<body background="static/img/background1.png">

<div id="header"></div>

<div class="page-wrap">
    <div class="table-card">
        <div class="card-head">
            <h3 class="card-title">我的借还记录</h3>
        </div>

        <div class="card-body-pad">
            <c:if test="${!empty succ}">
                <div class="alert alert-success">${succ}</div>
            </c:if>
            <c:if test="${!empty error}">
                <div class="alert alert-danger">${error}</div>
            </c:if>

            <div class="table-shell table-responsive">
                <table class="table table-modern">
                    <thead>
                    <tr>
                        <th>图书号</th>
                        <th>借出时间</th>
                        <th>归还时间</th>
                        <th>状态</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${list}" var="alog">
                        <tr>
                            <td><c:out value="${alog.bookId}"/></td>

                            <fmt:formatDate value="${alog.lendDate}" pattern="yyyy-MM-dd" var="lendDateOnly"/>
                            <fmt:formatDate value="${alog.lendDate}" pattern="yyyy-MM-dd HH:mm:ss" var="lendDateTime"/>
                            <td>
                                <c:choose>
                                    <c:when test="${empty alog.lendDate}">-</c:when>
                                    <c:when test="${fn:endsWith(lendDateTime, '00:00:00')}"><c:out value="${lendDateOnly}"/></c:when>
                                    <c:otherwise><c:out value="${lendDateTime}"/></c:otherwise>
                                </c:choose>
                            </td>

                            <fmt:formatDate value="${alog.backDate}" pattern="yyyy-MM-dd" var="backDateOnly"/>
                            <fmt:formatDate value="${alog.backDate}" pattern="yyyy-MM-dd HH:mm:ss" var="backDateTime"/>
                            <td>
                                <c:choose>
                                    <c:when test="${empty alog.backDate}">-</c:when>
                                    <c:when test="${fn:endsWith(backDateTime, '00:00:00')}"><c:out value="${backDateOnly}"/></c:when>
                                    <c:otherwise><c:out value="${backDateTime}"/></c:otherwise>
                                </c:choose>
                            </td>

                            <c:if test="${empty alog.backDate}">
                                <td><span class="status-badge status-unreturned">未还</span></td>
                            </c:if>
                            <c:if test="${!empty alog.backDate}">
                                <td><span class="status-badge status-returned">已还</span></td>
                            </c:if>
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
