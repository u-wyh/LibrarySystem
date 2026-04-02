<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>${readercard.name}的主页</title>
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
        
        $(document).ready(function() {
            $('.date-field').each(function() {
                var originalText = $(this).text();
                var formatted = formatDate(originalText);
                $(this).text(formatted);
            });
        });
    </script>
</head>
<body background="static/img/lizhi.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<div id="header" style="padding-bottom: 80px"></div>

<c:if test="${!empty succ}">
    <div class="alert alert-success alert-dismissable" style="max-width: 600px; margin: 20px auto 0; border-radius: 12px; border: none; box-shadow: 0 4px 12px rgba(0,0,0,0.1);">
        <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
        ${succ}
    </div>
</c:if>
<c:if test="${!empty error}">
    <div class="alert alert-danger alert-dismissable" style="max-width: 600px; margin: 20px auto 0; border-radius: 12px; border: none; box-shadow: 0 4px 12px rgba(0,0,0,0.1);">
        <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
        ${error}
    </div>
</c:if>

<div style="max-width: 600px; margin: 40px auto; padding: 0 20px;">
    <div class="glass-card">
        <div class="card-header">
            <h2 class="card-title">我的信息</h2>
        </div>
        <div class="card-body">
            <div class="info-row">
                <span class="info-label">读者证号</span>
                <span class="info-value">${readerinfo.readerId}</span>
            </div>
            <div class="info-row">
                <span class="info-label">姓名</span>
                <span class="info-value">${readerinfo.name}</span>
            </div>
            <div class="info-row">
                <span class="info-label">性别</span>
                <span class="info-value">${readerinfo.sex}</span>
            </div>
            <div class="info-row">
                <span class="info-label">生日</span>
                <span class="info-value date-field">${readerinfo.birth}</span>
            </div>
            <div class="info-row">
                <span class="info-label">地址</span>
                <span class="info-value">${readerinfo.address}</span>
            </div>
            <div class="info-row">
                <span class="info-label">电话</span>
                <span class="info-value">${readerinfo.phone}</span>
            </div>
        </div>
        <div class="card-footer">
            <a href="reader_info_edit.html" class="edit-btn">修改信息</a>
        </div>
    </div>
</div>

<style>
    .glass-card {
        background: rgba(255, 255, 255, 0.1);
        backdrop-filter: blur(10px);
        -webkit-backdrop-filter: blur(10px);
        border: 1px solid rgba(255, 255, 255, 0.2);
        border-radius: 16px;
        box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        overflow: hidden;
        animation: fadeInUp 0.6s ease-out;
    }
    
    @keyframes fadeInUp {
        from {
            opacity: 0;
            transform: translateY(30px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }
    
    .card-header {
        padding: 30px 30px 20px;
        border-bottom: 1px solid rgba(255, 255, 255, 0.1);
    }
    
    .card-title {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 28px;
        font-weight: 600;
        color: #ffffff;
        margin: 0;
        letter-spacing: 1px;
        text-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
    }
    
    .card-body {
        padding: 30px;
    }
    
    .info-row {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 20px 0;
        border-bottom: 1px solid rgba(255, 255, 255, 0.08);
        transition: all 0.3s ease;
    }
    
    .info-row:last-child {
        border-bottom: none;
    }
    
    .info-row:hover {
        background: rgba(255, 255, 255, 0.05);
        padding-left: 10px;
    }
    
    .info-label {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 15px;
        color: rgba(255, 255, 255, 0.7);
        font-weight: 500;
        letter-spacing: 0.5px;
    }
    
    .info-value {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 16px;
        color: #ffffff;
        font-weight: 500;
        text-shadow: 0 1px 4px rgba(0, 0, 0, 0.2);
    }
    
    .card-footer {
        padding: 20px 30px;
        border-top: 1px solid rgba(255, 255, 255, 0.1);
        text-align: center;
    }
    
    .edit-btn {
        display: inline-block;
        padding: 12px 40px;
        background: linear-gradient(135deg, rgba(37, 198, 252, 0.8) 0%, rgba(37, 198, 252, 0.6) 100%);
        border: 1px solid rgba(37, 198, 252, 0.3);
        border-radius: 25px;
        color: #ffffff;
        font-size: 15px;
        font-weight: 600;
        text-decoration: none;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        box-shadow: 0 4px 12px rgba(37, 198, 252, 0.2);
        cursor: pointer;
    }
    
    .edit-btn:hover {
        transform: translateY(-2px) scale(1.02);
        background: linear-gradient(135deg, rgba(37, 198, 252, 0.9) 0%, rgba(37, 198, 252, 0.7) 100%);
        box-shadow: 0 6px 20px rgba(37, 198, 252, 0.3);
    }
    
    .edit-btn:active {
        transform: translateY(0) scale(1);
    }
    
    .alert {
        border-radius: 12px;
        border: none;
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        animation: fadeInDown 0.4s ease-out;
    }
    
    @keyframes fadeInDown {
        from {
            opacity: 0;
            transform: translateY(-20px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }
    
    .alert-success {
        background: rgba(40, 167, 69, 0.15);
        color: #d4edda;
        border-left: 4px solid #28a745;
    }
    
    .alert-danger {
        background: rgba(220, 53, 69, 0.15);
        color: #f8d7da;
        border-left: 4px solid #dc3545;
    }
    
    .close {
        color: #ffffff;
        opacity: 0.8;
        text-shadow: 0 1px 0 #000;
    }
    
    .close:hover {
        opacity: 1;
    }
</style>

</body>
</html>
