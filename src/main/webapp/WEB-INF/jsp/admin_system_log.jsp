<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>系统日志 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
        var ctx = '${pageContext.request.contextPath}';

        function searchLogs() {
            var params = {
                logType:   $('#logType').val(),
                keyword:   $('#keyword').val(),
                startDate: $('#startDate').val(),
                endDate:   $('#endDate').val()
            };
            var url = ctx + '/admin_system_log.html?' + $.param(params);
            location.href = url;
        }

        function resetSearch() {
            $('#logType').val('');
            $('#keyword').val('');
            $('#startDate').val('');
            $('#endDate').val('');
        }

        function goPage(p) {
            var params = {
                logType:   '${logType}',
                keyword:   '${keyword}',
                startDate: '${startDate}',
                endDate:   '${endDate}',
                page:      p
            };
            location.href = ctx + '/admin_system_log.html?' + $.param(params);
        }
    </script>
</head>
<body style="margin: 0; padding-top: 80px;">
    <div id="header"></div>

    <div class="container">
        <div class="row" style="margin-top: 30px;">
            <div class="col-md-12">
                <div class="panel panel-primary">
                    <div class="panel-heading">
                        <h3 class="panel-title">系统操作日志（共 ${total} 条）</h3>
                    </div>
                    <div class="panel-body">
                        <div class="row" style="margin-bottom: 20px;">
                            <div class="col-md-3">
                                <select class="form-control" id="logType">
                                    <option value="">全部类型</option>
                                    <option value="LOGIN"           ${logType == 'LOGIN'           ? 'selected' : ''}>登录</option>
                                    <option value="BORROW"          ${logType == 'BORROW'          ? 'selected' : ''}>借书</option>
                                    <option value="RETURN"          ${logType == 'RETURN'          ? 'selected' : ''}>还书</option>
                                    <option value="RESERVE"         ${logType == 'RESERVE'         ? 'selected' : ''}>预约</option>
                                    <option value="BOOK_MGMT"       ${logType == 'BOOK_MGMT'       ? 'selected' : ''}>图书管理</option>
                                    <option value="READER_MGMT"     ${logType == 'READER_MGMT'     ? 'selected' : ''}>读者管理</option>
                                    <option value="LIBRARIAN_MGMT"  ${logType == 'LIBRARIAN_MGMT'  ? 'selected' : ''}>馆员管理</option>
                                    <option value="ROLE_MGMT"       ${logType == 'ROLE_MGMT'       ? 'selected' : ''}>角色管理</option>
                                    <option value="BACKUP"          ${logType == 'BACKUP'          ? 'selected' : ''}>数据备份</option>
                                    <option value="SYSTEM"          ${logType == 'SYSTEM'          ? 'selected' : ''}>系统</option>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <input type="text" class="form-control" id="keyword" placeholder="关键词搜索" value="${keyword}">
                            </div>
                            <div class="col-md-3">
                                <input type="date" class="form-control" id="startDate" value="${startDate}">
                            </div>
                            <div class="col-md-3">
                                <input type="date" class="form-control" id="endDate" value="${endDate}">
                            </div>
                        </div>
                        <div class="row" style="margin-bottom: 20px;">
                            <div class="col-md-12">
                                <button class="btn btn-primary" onclick="searchLogs()">搜索</button>
                                <button class="btn btn-default" onclick="resetSearch()">重置</button>
                            </div>
                        </div>

                        <table class="table table-striped">
                            <thead>
                                <tr>
                                    <th>日志ID</th>
                                    <th>操作类型</th>
                                    <th>用户</th>
                                    <th>操作时间</th>
                                    <th>IP地址</th>
                                    <th>状态</th>
                                    <th>操作描述</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${logs}" var="log">
                                    <tr>
                                        <td>${log.logId}</td>
                                        <td><span class="label label-info">${log.logType}</span></td>
                                        <td>${log.username} <small class="text-muted">(${log.userType})</small></td>
                                        <td><fmt:formatDate value="${log.createTime}" pattern="yyyy-MM-dd HH:mm:ss"/></td>
                                        <td>${log.ipAddress}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${log.status == 'SUCCESS'}">
                                                    <span class="label label-success">成功</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="label label-danger">失败</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            ${log.action}
                                            <c:if test="${log.status == 'FAIL' && log.errorMsg != null}">
                                                <br><small class="text-danger">${log.errorMsg}</small>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty logs}">
                                    <tr><td colspan="7" class="text-center">暂无日志记录</td></tr>
                                </c:if>
                            </tbody>
                        </table>

                        <c:if test="${totalPages > 1}">
                            <nav>
                                <ul class="pagination">
                                    <li class="${currentPage == 1 ? 'disabled' : ''}">
                                        <a href="javascript:goPage(${currentPage - 1})">&laquo;</a>
                                    </li>
                                    <c:forEach begin="1" end="${totalPages}" var="p">
                                        <li class="${p == currentPage ? 'active' : ''}">
                                            <a href="javascript:goPage(${p})">${p}</a>
                                        </li>
                                    </c:forEach>
                                    <li class="${currentPage == totalPages ? 'disabled' : ''}">
                                        <a href="javascript:goPage(${currentPage + 1})">&raquo;</a>
                                    </li>
                                </ul>
                            </nav>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>

</body>
</html>
