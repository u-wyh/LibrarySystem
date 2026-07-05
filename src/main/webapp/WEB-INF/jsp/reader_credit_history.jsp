<%-- 作用：读者信用分变动时间线。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>信用分记录 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body { background:#f5f7fa; padding-top:100px; }
        .panel { border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.08); }
        .timeline { position: relative; padding-left: 30px; }
        .timeline::before { content:''; position:absolute; left:8px; top:0; bottom:0; width:2px; background:#e0e0e0; }
        .timeline-item { position: relative; margin-bottom: 16px; padding: 12px 16px; background:white;
            border-radius:8px; box-shadow:0 1px 3px rgba(0,0,0,0.06); }
        .timeline-item::before { content:''; position:absolute; left:-25px; top:16px; width:12px; height:12px;
            background:#25c6fc; border-radius:50%; border:2px solid white; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="container">
    <h2>📈 信用分记录</h2>

    <div class="row">
        <div class="col-md-4">
            <div class="panel panel-default" style="text-align:center;">
                <div class="panel-body">
                    <div style="color:#999;font-size:14px;">当前信用分</div>
                    <div style="font-size:48px;font-weight:bold;color:#2c3e50;">${credit.creditScore}</div>
                    <div>
                        <span class="label ${credit.creditLevel == '冻结' ? 'label-danger' : (credit.creditLevel == '特权' ? 'label-success' : 'label-info')}">
                            ${credit.creditLevel}
                        </span>
                    </div>
                    <hr>
                    <div style="font-size:13px;color:#666;">
                        累计借阅：${credit.totalBorrowed} 本<br>
                        累计归还：${credit.totalReturned} 本<br>
                        累计罚金：${credit.totalFined} 元
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-8">
            <div class="panel panel-default">
                <div class="panel-heading"><strong>近期信用分变动</strong></div>
                <div class="panel-body timeline">
                    <c:if test="${empty events}">
                        <p style="color:#999;text-align:center;padding:30px;">
                            暂无明细记录。<br>
                            <small>当您还书、产生罚金或遗失图书时，系统将自动记录扣分事件。</small>
                        </p>
                    </c:if>
                    <c:forEach var="e" items="${events}">
                        <div class="timeline-item">
                            <strong>${e.reason}</strong>
                            <span style="color:${e.delta >= 0 ? '#27ae60' : '#e74c3c'};">
                                ${e.delta >= 0 ? '+' : ''}${e.delta}
                            </span>
                            <span style="float:right;color:#999;font-size:12px;">${e.time}</span>
                            <div style="font-size:12px;color:#666;">变动后：${e.afterScore}</div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
