<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 作用：管理员修改密码页，用于后台账号密码更新。 --%>
<html>
<head>
    <title>更改密码</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        })
    </script>
</head>
<body background="static/img/book2.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<div id="header"></div>

<div style="max-width: 450px; margin: 60px auto; padding: 0 20px;">
    <div class="glass-card">
        <div class="card-header">
            <h2 class="card-title">密码修改</h2>
        </div>
        <div class="card-body">
            <form method="post" action="admin_repasswd_do" id="repasswdForm">
                <div class="form-group">
                    <input type="password" id="oldPasswd" name="oldPasswd" placeholder="输入旧密码" class="form-input">
                </div>
                <div class="form-group">
                    <input type="password" id="newPasswd" name="newPasswd" placeholder="输入新密码" class="form-input">
                </div>
                <div class="form-group">
                    <input type="password" id="reNewPasswd" name="reNewPasswd" placeholder="再次输入新密码" class="form-input">
                </div>
                <div class="form-footer">
                    <button type="submit" class="submit-btn">提交</button>
                </div>
                <div class="message-box" id="tishi"></div>
            </form>
        </div>
    </div>
</div>

<style>
    .glass-card {
        background: rgba(255, 255, 255, 0.1);
        backdrop-filter: blur(8px);
        -webkit-backdrop-filter: blur(8px);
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
        text-align: center;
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
    
    .form-group {
        margin-bottom: 20px;
    }
    
    .form-input {
        width: 100%;
        padding: 14px 16px;
        background: rgba(255, 255, 255, 0.08);
        border: 1px solid rgba(255, 255, 255, 0.2);
        border-radius: 10px;
        color: #ffffff;
        font-size: 15px;
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        box-sizing: border-box;
    }
    
    .form-input:focus {
        outline: none;
        background: rgba(255, 255, 255, 0.12);
        border-color: rgba(37, 198, 252, 0.5);
        box-shadow: 0 0 0 3px rgba(37, 198, 252, 0.1);
    }
    
    .form-input::placeholder {
        color: rgba(255, 255, 255, 0.4);
    }
    
    .form-footer {
        padding-top: 10px;
        text-align: center;
    }
    
    .submit-btn {
        width: 100%;
        height: 45px;
        padding: 0;
        background: linear-gradient(135deg, rgba(37, 198, 252, 0.9) 0%, rgba(37, 198, 252, 0.7) 100%);
        border: 1px solid rgba(37, 198, 252, 0.3);
        border-radius: 10px;
        color: #ffffff;
        font-size: 16px;
        font-weight: 600;
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        box-shadow: 0 4px 12px rgba(37, 198, 252, 0.2);
        cursor: pointer;
    }
    
    .submit-btn:hover {
        transform: translateY(-2px);
        background: linear-gradient(135deg, rgba(37, 198, 252, 1) 0%, rgba(37, 198, 252, 0.8) 100%);
        box-shadow: 0 6px 20px rgba(37, 198, 252, 0.3);
    }
    
    .submit-btn:active {
        transform: translateY(0);
    }
    
    .message-box {
        margin-top: 20px;
        padding: 12px;
        border-radius: 8px;
        font-size: 14px;
        text-align: center;
        font-weight: 500;
        animation: fadeIn 0.3s ease-out;
    }
    
    @keyframes fadeIn {
        from {
            opacity: 0;
        }
        to {
            opacity: 1;
        }
    }
    
    .message-error {
        background: rgba(220, 53, 69, 0.15);
        color: #dc3545;
        border: 1px solid rgba(220, 53, 69, 0.3);
    }
    
    .message-success {
        background: rgba(40, 167, 69, 0.15);
        color: #28a745;
        border: 1px solid rgba(40, 167, 69, 0.3);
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

<script>
    $(document).keyup(function() {
        var newPasswd = $("#newPasswd").val();
        var reNewPasswd = $("#reNewPasswd").val();
        var messageBox = $("#tishi");
        
        if (newPasswd !== "" && reNewPasswd !== "" && newPasswd !== reNewPasswd) {
            messageBox.text("两次输入的新密码不同，请检查!");
            messageBox.removeClass().addClass('message-box message-error');
        } else {
            messageBox.text("");
            messageBox.removeClass();
        }
    })

    $("#repasswdForm").submit(function() {
        var oldPasswd = $("#oldPasswd").val().trim();
        var newPasswd = $("#newPasswd").val().trim();
        var reNewPasswd = $("#reNewPasswd").val().trim();
        var messageBox = $("#tishi");
        
        if (oldPasswd === '' || newPasswd === '' || reNewPasswd === '') {
            messageBox.text("请填写完整!");
            messageBox.removeClass().addClass('message-box message-error');
            return false;
        } else if (newPasswd !== reNewPasswd) {
            messageBox.text("两次输入的新密码不同，请检查!");
            messageBox.removeClass().addClass('message-box message-error');
            return false;
        }
        return true;
    });
</script>

</body>
</html>
