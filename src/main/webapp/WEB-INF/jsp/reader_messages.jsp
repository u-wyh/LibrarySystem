<%-- 作用：读者消息盒子。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>消息盒子 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body { background:#f5f7fa; padding-top:100px; }
        .panel { border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.08); }
        .msg-item { padding: 14px 18px; border-bottom: 1px solid #f0f0f0; display: flex; }
        .msg-item.unread { background: #fffbea; font-weight: 600; }
        .msg-item.unread::before { content: '●'; color: #e74c3c; margin-right: 8px; }
        .msg-title { font-size: 15px; }
        .msg-content { font-size: 13px; color: #666; margin-top: 4px; }
        .msg-time { font-size: 12px; color: #999; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="container">
    <h2>📬 消息盒子 <small class="text-danger">未读 ${unread}</small></h2>
    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>

    <div class="panel panel-default">
        <div class="panel-heading" style="display:flex;justify-content:space-between;">
            <div>
                <a href="reader_messages.html?type=all" class="btn btn-sm ${type == 'all' ? 'btn-primary' : 'btn-default'}">全部</a>
                <a href="reader_messages.html?type=DUE_SOON" class="btn btn-sm ${type == 'DUE_SOON' ? 'btn-primary' : 'btn-default'}">到期提醒</a>
                <a href="reader_messages.html?type=OVERDUE_REMIND" class="btn btn-sm ${type == 'OVERDUE_REMIND' ? 'btn-primary' : 'btn-default'}">催还通知</a>
                <a href="reader_messages.html?type=PICKUP_NOTICE" class="btn btn-sm ${type == 'PICKUP_NOTICE' ? 'btn-primary' : 'btn-default'}">到馆通知</a>
                <a href="reader_messages.html?type=SYSTEM" class="btn btn-sm ${type == 'SYSTEM' ? 'btn-primary' : 'btn-default'}">系统通知</a>
            </div>
            <a href="reader_message_read_all.html" class="btn btn-success btn-sm" onclick="return confirm('将所有未读消息标记为已读？');">全部已读</a>
        </div>
        <c:forEach var="m" items="${messages}">
            <div class="msg-item ${m.isRead == 0 ? 'unread' : ''}">
                <div style="flex:1;">
                    <div class="msg-title">${m.title}</div>
                    <div class="msg-content">${m.content}</div>
                </div>
                <div style="text-align:right; min-width:160px;">
                    <div class="msg-time"><fmt:formatDate value="${m.createDate}" pattern="yyyy-MM-dd HH:mm"/></div>
                    <div style="margin-top:8px;">
                        <c:if test="${m.isRead == 0}">
                            <a href="reader_message_read.html?msgId=${m.msgId}" class="btn btn-xs btn-link">标为已读</a>
                        </c:if>
                        <a href="reader_message_delete.html?msgId=${m.msgId}" class="btn btn-xs btn-link"
                           onclick="return confirm('确定删除？');">删除</a>
                    </div>
                </div>
            </div>
        </c:forEach>
        <c:if test="${empty messages}">
            <div class="text-center" style="color:#999;padding:40px;">暂无消息</div>
        </c:if>
    </div>
</div>
</body>
</html>
