<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>我的借还</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js" ></script>
    <script>
        $(function () {
            $('#header').load('reader_header.html');
        })
        
        function formatDate(dateString) {
            if (!dateString) return '-';
            var date = new Date(dateString);
            if (isNaN(date.getTime())) return dateString;
            
            var year = date.getFullYear();
            var month = String(date.getMonth() + 1).padStart(2, '0');
            var day = String(date.getDate()).padStart(2, '0');
            
            return year + '-' + month + '-' + day;
        }
        
        function formatTime(dateString) {
            if (!dateString) return '-';
            var date = new Date(dateString);
            if (isNaN(date.getTime())) return dateString;
            
            var year = date.getFullYear();
            var month = String(date.getMonth() + 1).padStart(2, '0');
            var day = String(date.getDate()).padStart(2, '0');
            var hours = String(date.getHours()).padStart(2, '0');
            var minutes = String(date.getMinutes()).padStart(2, '0');
            
            return year + '-' + month + '-' + day + ' ' + hours + ':' + minutes;
        }
        
        $(document).ready(function() {
            $('.date-field').each(function() {
                var originalText = $(this).text();
                var formatted = formatDate(originalText);
                $(this).text(formatted);
            });
            
            $('.datetime-field').each(function() {
                var originalText = $(this).text();
                var formatted = formatTime(originalText);
                $(this).text(formatted);
            });
        });
    </script>
</head>
<body background="static/img/background1.png" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<div id="header"></div>

<style>
    .modern-container {
        width: 90%;
        margin: 0 auto;
        padding-top: 80px;
    }
    .page-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 30px;
        padding: 20px;
        background: rgba(255, 255, 255, 0.95);
        border-radius: 12px;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
    }
    .page-title {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 28px;
        font-weight: 600;
        color: #333;
        margin: 0;
    }
    .search-box {
        display: flex;
        align-items: center;
        gap: 10px;
    }
    .search-input {
        position: relative;
    }
    .search-input input {
        padding: 10px 40px 10px 15px;
        border: 1px solid #e0e0e0;
        border-radius: 8px;
        font-size: 14px;
        width: 280px;
        transition: all 0.3s ease;
    }
    .search-input input:focus {
        outline: none;
        border-color: #25c6fc;
        box-shadow: 0 0 0 3px rgba(37, 198, 252, 0.1);
    }
    .search-icon {
        position: absolute;
        left: 12px;
        top: 50%;
        transform: translateY(-50%);
        color: #999;
        font-size: 16px;
    }
    .search-btn {
        padding: 10px 20px;
        background: #25c6fc;
        border: none;
        border-radius: 8px;
        color: white;
        font-size: 14px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.3s ease;
    }
    .search-btn:hover {
        background: #1aa0d6;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(37, 198, 252, 0.3);
    }
    .table-container {
        background: rgba(255, 255, 255, 0.95);
        border-radius: 12px;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.08);
        overflow: hidden;
    }
    .modern-table {
        width: 100%;
        border-collapse: separate;
        border-spacing: 0;
    }
    .modern-table thead {
        background: #f8f9fa;
    }
    .modern-table th {
        padding: 16px 12px;
        text-align: left;
        font-weight: 600;
        color: #333;
        border-bottom: 2px solid #e9ecef;
        font-size: 16px;
        letter-spacing: 0.5px;
    }
    .modern-table td {
        padding: 18px 12px;
        border-bottom: 1px solid #e9ecef;
        font-size: 16px;
        color: #555;
    }
    .modern-table tbody tr:hover {
        background: rgba(37, 198, 252, 0.05);
    }
    .action-link {
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 14px;
        font-weight: 500;
        text-decoration: none;
        transition: all 0.3s ease;
        display: inline-block;
    }
    .action-detail {
        color: #25c6fc;
        background: rgba(37, 198, 252, 0.1);
    }
    .action-detail:hover {
        background: rgba(37, 198, 252, 0.15);
        color: #1aa0d6;
    }
    .action-edit {
        color: #856404;
        background: rgba(255, 193, 7, 0.1);
    }
    .action-edit:hover {
        background: rgba(255, 193, 7, 0.15);
        color: #6d5103;
    }
    .action-delete {
        color: #dc3545;
        background: rgba(220, 53, 69, 0.1);
    }
    .action-delete:hover {
        background: rgba(220, 53, 69, 0.15);
        color: #c82333;
    }
    .pagination-container {
        padding: 20px;
        text-align: center;
    }
    .alert {
        border-radius: 8px;
        border: none;
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
    }
    .alert-success {
        background: rgba(40, 167, 69, 0.1);
        color: #155724;
    }
    .alert-danger {
        background: rgba(220, 53, 69, 0.1);
        color: #721c24;
    }
</style>

<div class="modern-container">
    <div class="page-header">
        <h1 class="page-title">我的借还日志</h1>
    </div>

    <c:if test="${!empty succ}">
        <div class="alert alert-success alert-dismissable" style="margin-bottom: 20px;">
            <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
            ${succ}
        </div>
    </c:if>
    <c:if test="${!empty error}">
        <div class="alert alert-danger alert-dismissable" style="margin-bottom: 20px;">
            <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
            ${error}
        </div>
    </c:if>

    <div class="table-container">
        <table class="modern-table">
            <thead>
            <tr>
                <th>图书号</th>
                <th>借出日期</th>
                <th>归还日期</th>
                <th>状态</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${list}" var="alog">
                <tr>
                    <td><c:out value="${alog.bookId}"></c:out></td>
                    <td><span class="date-field"><c:out value="${alog.lendDate}"></c:out></span></td>
                    <td><span class="date-field"><c:out value="${alog.backDate}"></c:out></span></td>
                    <c:if test="${empty alog.backDate}">
                        <td><span class="status-badge status-unreturned">未还</span></td>
                    </c:if>
                    <c:if test="${!empty alog.backDate}">
                        <td><span class="status-badge status-returned">已还</span></td>
                    </c:if>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<style>
    .status-badge {
        display: inline-block;
        padding: 4px 12px;
        border-radius: 12px;
        font-size: 13px;
        font-weight: 600;
        letter-spacing: 0.3px;
    }
    
    .status-unreturned {
        background: rgba(220, 53, 69, 0.15);
        color: #dc3545;
        border: 1px solid rgba(220, 53, 69, 0.3);
    }
    
    .status-returned {
        background: rgba(40, 167, 69, 0.15);
        color: #28a745;
        border: 1px solid rgba(40, 167, 69, 0.3);
    }
</style>

</body>
</html>
