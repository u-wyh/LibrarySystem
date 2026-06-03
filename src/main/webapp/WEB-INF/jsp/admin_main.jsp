<%@ page contentType="text/html;charset=UTF-8"  %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 作用：管理员后台首页，集中展示系统管理入口与常用操作导航。 --%>
<html>
<head>
    <title>管理主页</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js" ></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        })
    </script>
</head>
<body background="static/img/ben_tu.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<style>
    .glass-card {
        position: fixed;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        width: 650px;
        padding: 50px;
        background: rgba(255, 255, 255, 0.2);
        backdrop-filter: blur(12px);
        -webkit-backdrop-filter: blur(12px);
        border: 1px solid rgba(255, 255, 255, 0.4);
        border-radius: 16px;
        box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        text-align: center;
        animation: fadeInUp 0.8s ease-out;
    }
    .glass-card-content {
        color: #ffffff;
    }
    .glass-card-title {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 42px;
        font-weight: 600;
        margin-bottom: 16px;
        text-shadow: 0 2px 4px rgba(0, 0, 0, 0.2);
    }
    .glass-card-subtitle {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 24px;
        color: rgba(255, 255, 255, 0.9);
        margin-bottom: 32px;
        font-weight: 400;
    }
    .glass-card-description {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 18px;
        line-height: 1.8;
        color: rgba(255, 255, 255, 0.85);
        margin: 0;
        text-align: justify;
    }
    @keyframes fadeInUp {
        from {
            opacity: 0;
            transform: translate(-50%, -40%);
        }
        to {
            opacity: 1;
            transform: translate(-50%, -50%);
        }
    }
</style>

<div id="header"></div>

<div class="glass-card">
    <div class="glass-card-content">
        <h1 class="glass-card-title">上海大学图书管理系统</h1>
        <p class="glass-card-subtitle">智能·高效·便捷</p>
        <p class="glass-card-description">
            本系统提供全面的图书管理功能，包括图书查询、借阅管理、读者管理等。
            旨在为师生提供便捷的图书服务，提升图书馆管理效率。
        </p>
    </div>
</div>

<!-- 逾期审查结果展示 -->
<c:if test="${!empty overdueResults}">
    <div class="container" style="margin-top: 480px; margin-bottom: 40px;">
        <div class="panel panel-warning">
            <div class="panel-heading">
                <h3 class="panel-title">逾期审查处理结果</h3>
            </div>
            <div class="panel-body">
                <table class="table table-bordered table-hover">
                    <thead>
                    <tr>
                        <th>读者编号</th>
                        <th>读者姓名</th>
                        <th>图书名称</th>
                        <th>逾期天数</th>
                        <th>滞纳金(元)</th>
                        <th>扣除信用分</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${overdueResults}" var="row">
                        <tr>
                            <td>${row.reader_id_out}</td>
                            <td>${row.reader_name_out}</td>
                            <td>${row.book_name_out}</td>
                            <td><span class="label label-danger">${row.overdue_days_out}</span></td>
                            <td>${row.fine_amount_out}</td>
                            <td>${row.credit_deduct_out}</td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</c:if>
<div class="modal fade" id="myModal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal" aria-hidden="true">
                    &times;
                </button>
                <h4 class="modal-title" id="myModalLabel">
                    温馨提示
                </h4>
            </div>
            <div class="modal-body">
                使用结束后请安全退出。
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" data-dismiss="modal">知道了
                </button>
            </div>
        </div>
    </div>
</div>
<c:if test="${!empty login}">
    <script>
        $(function () {
            $("#myModal").modal({
                show: true
            })
        })
    </script>
</c:if>

</body>
</html>
