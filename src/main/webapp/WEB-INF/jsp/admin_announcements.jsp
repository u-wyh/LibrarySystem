<%-- 作用：管理员公告管理列表页。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>公告管理</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('admin_header.html'); });</script>
    <style>
        body {
            background: #eef3f8;
            padding-top: 96px;
            color: #263445;
        }
        .page-wrap {
            width: 1120px;
            margin: 0 auto 44px;
        }
        .page-title {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 18px;
        }
        .page-title h3 {
            margin: 0;
            font-size: 24px;
            font-weight: 600;
        }
        .page-title p {
            margin: 6px 0 0;
            color: #7b8794;
        }
        .notice-card {
            background: #fff;
            border: 1px solid #dfe7ef;
            border-radius: 8px;
            box-shadow: 0 8px 24px rgba(38, 52, 69, 0.08);
            overflow: hidden;
        }
        .toolbar-btn {
            border-radius: 4px;
            padding: 9px 16px;
            font-weight: 600;
        }
        .table {
            margin-bottom: 0;
        }
        .table thead th {
            background: #f7fafc;
            border-bottom: 1px solid #dfe7ef !important;
            color: #5b6776;
            font-weight: 600;
            padding: 14px 16px !important;
        }
        .table tbody td {
            vertical-align: middle !important;
            padding: 14px 16px !important;
            border-top: 1px solid #edf1f5 !important;
        }
        .seq-no {
            font-weight: 600;
            color: #263445;
        }
        .real-id {
            display: block;
            margin-top: 2px;
            color: #a3acb8;
            font-size: 12px;
        }
        .title-cell {
            max-width: 320px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
            font-weight: 600;
        }
        .status-label {
            display: inline-block;
            min-width: 58px;
            padding: 5px 9px;
            border-radius: 12px;
            font-weight: 500;
        }
        .target-pill {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 14px;
            background: #eef6ff;
            color: #2f6fa8;
            font-size: 12px;
        }
        .action-group .btn {
            margin-right: 4px;
            border-radius: 4px;
        }
        .empty-row {
            padding: 42px !important;
            color: #8a95a3;
        }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>
    <div class="page-title">
        <div>
            <h3>公告管理</h3>
            <p>维护面向老师、学生、管理员或所有人的图书馆通知。</p>
        </div>
        <a class="btn btn-primary toolbar-btn" href="admin_announcement_add.html">
            <span class="glyphicon glyphicon-plus"></span> 新增公告
        </a>
    </div>
    <div class="notice-card">
        <table class="table table-hover">
            <thead>
            <tr>
                <th style="width:70px;">编号</th>
                <th>标题</th>
                <th style="width:90px;">状态</th>
                <th style="width:130px;">接收对象</th>
                <th style="width:120px;">发布人</th>
                <th style="width:170px;">发布时间</th>
                <th style="width:260px;">操作</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="a" items="${announcements}" varStatus="vs">
                <tr>
                    <td>
                        <span class="seq-no">${vs.index + 1}</span>
                        <span class="real-id">ID ${a.annId}</span>
                    </td>
                    <td class="title-cell">${a.title}</td>
                    <td>
                        <c:choose>
                            <c:when test="${a.status == 'PUBLISHED'}"><span class="label label-success status-label">已发布</span></c:when>
                            <c:otherwise><span class="label label-default status-label">草稿</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td><span class="target-pill">${a.targetText}</span></td>
                    <td>${empty a.publisherName ? '管理员' : a.publisherName}</td>
                    <td><fmt:formatDate value="${a.publishTime}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td class="action-group">
                        <a class="btn btn-xs btn-info" href="admin_announcement_edit.html?annId=${a.annId}">编辑</a>
                        <c:choose>
                            <c:when test="${a.status == 'PUBLISHED'}">
                                <a class="btn btn-xs btn-default" href="admin_announcement_status.html?annId=${a.annId}&status=DRAFT">转为草稿</a>
                            </c:when>
                            <c:otherwise>
                                <a class="btn btn-xs btn-success" href="admin_announcement_status.html?annId=${a.annId}&status=PUBLISHED">发布</a>
                            </c:otherwise>
                        </c:choose>
                        <a class="btn btn-xs btn-danger" href="admin_announcement_delete.html?annId=${a.annId}"
                           onclick="return confirm('确定删除这条公告吗？');">删除</a>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty announcements}">
                <tr><td colspan="7" class="text-center empty-row">暂无公告，点击右上角新增公告。</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
