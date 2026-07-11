<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>信用分管理 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            var headerType = '${headerType}';
            if (headerType === 'librarian') {
                $('#header').html($('#librarianHeaderTemplate').html());
            } else {
                $('#header').load('admin_header.html');
            }
        });
        var ctx = '${pageContext.request.contextPath}';

        function searchCredits() {
            var level = $('#levelFilter').val();
            var readerName = $('#readerName').val();
            location.href = ctx + '/admin_credit_list.html?' + $.param({ level: level, readerName: readerName });
        }

        function resetSearch() {
            $('#levelFilter').val('');
            $('#readerName').val('');
            location.href = ctx + '/admin_credit_list.html';
        }

        function viewCreditDetail(readerId) {
            $.getJSON(ctx + '/admin_credit_detail.html', { readerId: readerId }, function (res) {
                if (res.stateCode !== 1) { alert(res.msg); return; }
                var c = res.credit;
                var html = '读者：' + (c.reader_name || '') + '\n' +
                           '学号：' + (c.reader_no || '') + '\n' +
                           '类型：' + (c.reader_type || '') + '\n' +
                           '信用分：' + c.credit_score + '\n' +
                           '等级：' + c.credit_level + '\n' +
                           '借阅次数：' + c.total_borrowed + '\n' +
                           '归还次数：' + c.total_returned + '\n' +
                           '累计罚金：¥' + c.total_fined + '\n' +
                           '借阅上限：' + res.borrowLimit + ' 本\n' +
                           '借阅期限：' + res.borrowDays + ' 天';
                alert(html);
            });
        }
    </script>
</head>
<body style="margin: 0; padding-top: 80px;">
    <script type="text/template" id="librarianHeaderTemplate">
        <%@ include file="librarian_header.jsp" %>
    </script>
    <div id="header"></div>

    <div class="container">
        <div class="row" style="margin-top: 30px;">
            <div class="col-md-12">
                <div class="panel panel-primary">
                    <div class="panel-heading">
                        <h3 class="panel-title">读者信用分管理</h3>
                    </div>
                    <div class="panel-body">
                        <div class="row" style="margin-bottom: 20px;">
                            <div class="col-md-3">
                                <select class="form-control" id="levelFilter">
                                    <option value="">全部等级</option>
                                    <option value="正常" ${level == '正常' ? 'selected' : ''}>正常</option>
                                    <option value="冻结" ${level == '冻结' ? 'selected' : ''}>冻结</option>
                                    <option value="特权" ${level == '特权' ? 'selected' : ''}>特权</option>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <input type="text" class="form-control" id="readerName" placeholder="输入读者姓名或学号搜索" value="${readerName}">
                            </div>
                            <div class="col-md-4">
                                <button class="btn btn-primary" onclick="searchCredits()">搜索</button>
                                <button class="btn btn-default" onclick="resetSearch()">重置</button>
                            </div>
                        </div>

                        <table class="table table-striped">
                            <thead>
                                <tr>
                                    <th>读者编号</th>
                                    <th>姓名</th>
                                    <th>学号/工号</th>
                                    <th>类型</th>
                                    <th>信用分</th>
                                    <th>信用等级</th>
                                    <th>借阅次数</th>
                                    <th>归还次数</th>
                                    <th>累计罚金</th>
                                    <th>最后更新</th>
                                    <th>操作</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${credits}" var="credit">
                                    <tr>
                                        <td>${credit.reader_id}</td>
                                        <td>${credit.reader_name}</td>
                                        <td>${credit.reader_no}</td>
                                        <td>${credit.reader_type}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${credit.credit_score >= 90}">
                                                    <span class="label label-warning">${credit.credit_score}</span>
                                                </c:when>
                                                <c:when test="${credit.credit_score < 60}">
                                                    <span class="label label-danger">${credit.credit_score}</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="label label-success">${credit.credit_score}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${credit.credit_level == '特权'}">
                                                    <span class="label label-warning">特权</span>
                                                </c:when>
                                                <c:when test="${credit.credit_level == '冻结'}">
                                                    <span class="label label-danger">冻结</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="label label-success">正常</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>${credit.total_borrowed}</td>
                                        <td>${credit.total_returned}</td>
                                        <td>¥${credit.total_fined}</td>
                                        <td><fmt:formatDate value="${credit.update_time}" pattern="yyyy-MM-dd HH:mm"/></td>
                                        <td>
                                            <button class="btn btn-sm btn-info" onclick="viewCreditDetail(${credit.reader_id})">详情</button>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty credits}">
                                    <tr>
                                        <td colspan="11" class="text-center">暂无数据</td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
