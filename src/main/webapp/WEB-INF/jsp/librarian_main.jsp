<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>馆员首页 - 图书管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.min.js"></script>
    <style>
        body {
            background: #f5f7fa;
            padding-top: 80px;
            font-family: "Microsoft YaHei", Arial, sans-serif;
        }
        .welcome {
            margin: 30px 0 24px;
        }
        .quick-card {
            display: block;
            min-height: 132px;
            padding: 24px;
            margin-bottom: 20px;
            background: #fff;
            border: 1px solid #e6e9ef;
            border-radius: 8px;
            color: #2f3a4a;
            text-decoration: none;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }
        .quick-card:hover,
        .quick-card:focus {
            color: #2f3a4a;
            text-decoration: none;
            border-color: #9fb5ff;
            box-shadow: 0 8px 20px rgba(78, 104, 184, 0.12);
        }
        .quick-card .card-icon {
            display: inline-block;
            min-width: 54px;
            padding: 6px 10px;
            margin-bottom: 14px;
            border-radius: 16px;
            background: #eef2ff;
            color: #667eea;
            font-size: 13px;
            font-weight: 600;
            text-align: center;
        }
        .quick-card h3 {
            margin: 0 0 8px;
            font-size: 18px;
            font-weight: 600;
        }
        .quick-card p {
            margin: 0;
            color: #7a8494;
            line-height: 1.6;
        }
    </style>
</head>
<body>
<%@ include file="librarian_header.jsp" %>

<div class="container">
    <div class="welcome">
        <h2>馆员工作台</h2>
        <p class="text-muted">
            <c:choose>
                <c:when test="${not empty librarian}">当前登录：${librarian.name}（${librarian.employeeNo}）</c:when>
                <c:otherwise>请选择左侧业务入口开始处理图书馆事务。</c:otherwise>
            </c:choose>
        </p>
    </div>

    <div class="row">
        <div class="col-sm-6 col-md-4">
            <a class="quick-card" href="${pageContext.request.contextPath}/admin_books.html">
                <div class="card-icon">图书</div>
                <h3>图书列表</h3>
                <p>查询馆藏、维护图书信息，处理图书状态。</p>
            </a>
        </div>
        <div class="col-sm-6 col-md-4">
            <a class="quick-card" href="${pageContext.request.contextPath}/lib/reservations.html">
                <div class="card-icon">预约</div>
                <h3>预约审核</h3>
                <p>查看预约队列，确认取书或取消异常预约。</p>
            </a>
        </div>
        <div class="col-sm-6 col-md-4">
            <a class="quick-card" href="${pageContext.request.contextPath}/lib/overdue_list.html">
                <div class="card-icon">逾期</div>
                <h3>逾期催还</h3>
                <p>查看逾期借阅记录，发送催还通知并导出名单。</p>
            </a>
        </div>
        <div class="col-sm-6 col-md-4">
            <a class="quick-card" href="${pageContext.request.contextPath}/allreaders.html">
                <div class="card-icon">读者</div>
                <h3>读者管理</h3>
                <p>维护读者资料、导入读者数据。</p>
            </a>
        </div>
        <div class="col-sm-6 col-md-4">
            <a class="quick-card" href="${pageContext.request.contextPath}/lib/credit_list.html">
                <div class="card-icon">信用</div>
                <h3>信用分管理</h3>
                <p>查询读者信用状态，辅助借阅服务判断。</p>
            </a>
        </div>
        <div class="col-sm-6 col-md-4">
            <a class="quick-card" href="${pageContext.request.contextPath}/lib/suggestions.html">
                <div class="card-icon">荐购</div>
                <h3>荐购审核</h3>
                <p>处理读者荐购申请，维护馆藏补充流程。</p>
            </a>
        </div>
    </div>
</div>
</body>
</html>
