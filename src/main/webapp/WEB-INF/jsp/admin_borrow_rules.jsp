<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：管理员借阅规则配置页。 --%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>借阅规则配置 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('admin_header.html'); });</script>
    <style>
        body { background:#f4f8ff; margin:0; padding-top:90px; }
        .rule-wrap { width: 92%; max-width: 1120px; margin: 0 auto 40px; }
        .rule-card { background:#fff; border:1px solid #e8eef7; border-radius:12px; box-shadow:0 14px 34px rgba(18,33,60,.10); overflow:hidden; }
        .rule-head { padding:18px 22px; border-bottom:1px solid #edf1f7; display:flex; justify-content:space-between; align-items:center; }
        .rule-head h3 { margin:0; font-size:22px; font-weight:700; color:#1f2d3d; }
        .rule-body { padding:20px 22px 24px; }
        .help-line { color:#6b778c; margin-bottom:16px; }
        .table th { white-space:nowrap; background:#f8fbff; }
        .form-control { min-width: 96px; }
        .type-badge { display:inline-block; min-width:52px; padding:5px 10px; border-radius:999px; font-weight:700; text-align:center; }
        .teacher { color:#0958d9; background:#e6f4ff; }
        .student { color:#389e0d; background:#f6ffed; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="rule-wrap">
    <div class="rule-card">
        <div class="rule-head">
            <h3>借阅规则配置</h3>
            <span style="color:#8a94a6;">老师 / 学生分开配置</span>
        </div>
        <div class="rule-body">
            <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
            <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>
            <div class="help-line">
                修改后会立即影响借书、预约、还书逾期判断、逾期催还和滞纳金计算。
            </div>
            <table class="table table-bordered table-hover">
                <thead>
                <tr>
                    <th>读者类型</th>
                    <th>最大可借/预约总量</th>
                    <th>借阅天数</th>
                    <th>每日逾期罚金</th>
                    <th>最低信用分</th>
                    <th>最后更新</th>
                    <th style="width:110px;">操作</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="rule" items="${rules}">
                    <tr>
                        <form action="admin_borrow_rule_update.html" method="post">
                            <input type="hidden" name="readerType" value="${rule.readerType}">
                            <td>
                                <span class="type-badge ${rule.readerType == '老师' ? 'teacher' : 'student'}">${rule.readerType}</span>
                            </td>
                            <td><input class="form-control" type="number" name="maxBorrowCount" min="1" max="50" value="${rule.maxBorrowCount}" required></td>
                            <td><input class="form-control" type="number" name="borrowDays" min="1" max="365" value="${rule.borrowDays}" required></td>
                            <td><input class="form-control" type="number" name="finePerDay" min="0" max="99" step="0.01" value="${rule.finePerDay}" required></td>
                            <td><input class="form-control" type="number" name="minCreditScore" min="0" max="120" value="${rule.minCreditScore}" required></td>
                            <td><fmt:formatDate value="${rule.updateTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td><button class="btn btn-primary btn-sm" type="submit">保存</button></td>
                        </form>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>
