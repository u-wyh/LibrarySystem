<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:if test="${empty librarian}">
    <script>
        window.top.location.href = '${pageContext.request.contextPath}/login.html';
    </script>
</c:if>
<nav class="navbar navbar-default navbar-fixed-top" style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border: none; box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
    <div class="container">
        <div class="navbar-header">
            <button type="button" class="navbar-toggle collapsed" data-toggle="collapse" data-target="#navbar" aria-expanded="false">
                <span class="sr-only">Toggle navigation</span>
                <span class="icon-bar"></span>
                <span class="icon-bar"></span>
                <span class="icon-bar"></span>
            </button>
            <a class="navbar-brand" href="<c:url value="/lib/main.html"/>" style="color: white; font-weight: bold;">
                图书管理系统 - 馆员端
            </a>
        </div>

        <div class="collapse navbar-collapse" id="navbar">
            <ul class="nav navbar-nav">
                <li><a href="<c:url value="/lib/main.html"/>" style="color: white;">首页</a></li>
                <li class="dropdown">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown" role="button" style="color: white;">
                        图书管理 <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a href="<c:url value="/admin_books.html"/>">图书列表</a></li>
                        <li><a href="<c:url value="/lib/inventory.html"/>">图书盘点</a></li>
                    </ul>
                </li>
                <li class="dropdown">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown" role="button" style="color: white;">
                        借阅管理 <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a href="<c:url value="/lendlist.html"/>">借阅记录</a></li>
                        <li><a href="<c:url value="/lib/overdue_list.html"/>">逾期催还</a></li>
                        <li><a href="<c:url value="/lib/reservations.html"/>">预约审核</a></li>
                    </ul>
                </li>
                <li class="dropdown">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown" role="button" style="color: white;">
                        读者服务 <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a href="<c:url value="/allreaders.html"/>">读者管理</a></li>
                        <li><a href="<c:url value="/lib/credit_list.html"/>">信用分管理</a></li>
                        <li><a href="<c:url value="/lib/fine_process.html"/>">罚金处理</a></li>
                    </ul>
                </li>
                <li class="dropdown">
                    <a href="#" class="dropdown-toggle" data-toggle="dropdown" role="button" style="color: white;">
                        荐购审核 <span class="caret"></span>
                    </a>
                    <ul class="dropdown-menu">
                        <li><a href="<c:url value="/lib/suggestions.html"/>">荐购列表</a></li>
                    </ul>
                </li>
            </ul>

            <ul class="nav navbar-nav navbar-right">
                <li><a href="#" style="color: white;">
                    <c:if test="${not empty librarian}">
                        ${librarian.name} (${librarian.employeeNo})
                    </c:if>
                </a></li>
                <li><a href="<c:url value="/lib/logout.html"/>" style="color: white;">
                    退出
                </a></li>
            </ul>
        </div>
    </div>
</nav>
<script>
    (function () {
        function checkSession() {
            if (!window.jQuery) return;
            $.getJSON('${pageContext.request.contextPath}/api/sessionStatus', function (res) {
                if (!res || !res.loggedIn || res.identity !== 'LIBRARIAN') {
                    window.top.location.href = '${pageContext.request.contextPath}/login.html';
                }
            }).fail(function () {
                window.top.location.href = '${pageContext.request.contextPath}/login.html';
            });
        }
        setInterval(checkSession, 30000);
    })();
</script>
