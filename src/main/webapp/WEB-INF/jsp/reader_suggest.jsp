<%-- 作用：读者"图书荐购"提交页。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>图书荐购 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body { background:#f5f7fa; padding-top:100px; }
        .panel { border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.08); }
    </style>
</head>
<body>
<div id="header"></div>
<div class="container">
    <h2 style="margin-bottom:24px;">📚 图书荐购</h2>

    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

    <div class="panel panel-default" style="max-width:760px;">
        <div class="panel-heading"><strong>提交荐购</strong></div>
        <div class="panel-body">
            <form action="suggest/add.html" method="post" class="form-horizontal">
                <div class="form-group">
                    <label class="col-sm-2 control-label">书名 *</label>
                    <div class="col-sm-10"><input class="form-control" name="bookName" required maxlength="128"></div>
                </div>
                <div class="form-group">
                    <label class="col-sm-2 control-label">作者</label>
                    <div class="col-sm-10"><input class="form-control" name="author" maxlength="64"></div>
                </div>
                <div class="form-group">
                    <label class="col-sm-2 control-label">ISBN</label>
                    <div class="col-sm-10"><input class="form-control" name="isbn" maxlength="32"></div>
                </div>
                <div class="form-group">
                    <label class="col-sm-2 control-label">推荐理由</label>
                    <div class="col-sm-10">
                        <textarea class="form-control" name="reason" rows="4" maxlength="500"
                                  placeholder="为什么推荐此书？内容、价值、适用读者..."></textarea>
                    </div>
                </div>
                <div class="form-group">
                    <div class="col-sm-offset-2 col-sm-10">
                        <button type="submit" class="btn btn-primary">提交荐购</button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <div class="panel panel-default" style="max-width:900px; margin-top:20px;">
        <div class="panel-heading"><strong>我的荐购历史</strong></div>
        <table class="table">
            <thead><tr><th>书名</th><th>作者</th><th>推荐理由</th><th>提交时间</th><th>状态</th></tr></thead>
            <tbody>
            <c:forEach var="s" items="${suggestions}">
                <tr>
                    <td>${s.bookName}</td>
                    <td>${s.author}</td>
                    <td>${s.reason}</td>
                    <td><fmt:formatDate value="${s.createDate}" pattern="yyyy-MM-dd HH:mm"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${s.status == '待审核'}"><span class="label label-warning">待审核</span></c:when>
                            <c:when test="${s.status == '已通过'}"><span class="label label-success">已通过</span></c:when>
                            <c:otherwise><span class="label label-default">${s.status}</span></c:otherwise>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty suggestions}">
                <tr><td colspan="5" class="text-center" style="color:#999;padding:20px;">暂无记录</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>
