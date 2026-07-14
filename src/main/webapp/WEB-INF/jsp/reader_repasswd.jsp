<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 作用：读者修改密码页，用于更新读者登录密码。 --%>
<html>
<head>
    <title>密码修改</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body {
            background: linear-gradient(135deg, #74ABE2 0%, #5563DE 100%);
            background-attachment: fixed; margin:0; padding-top:70px;
            font-family: -apple-system, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
        }
        .page-wrap { max-width:440px; margin:50px auto; padding:0 16px; }
        .form-card {
            background:#fff; border-radius:16px; padding:36px 32px 28px;
            box-shadow:0 4px 30px rgba(0,0,0,0.1);
            animation:fadeUp .4s ease;
        }
        @keyframes fadeUp { from{opacity:0;transform:translateY(20px)} to{opacity:1;transform:translateY(0)} }
        .form-card h3 {
            margin:0 0 4px; font-size:22px; font-weight:600; color:#2c3e50; text-align:center;
        }
        .form-card .sub { text-align:center; color:#8c8f9c; font-size:13px; margin-bottom:28px; }
        .form-group { margin-bottom:18px; }
        .form-group label { display:block; font-size:13px; color:#555; margin-bottom:6px; font-weight:500; }
        .form-group input {
            width:100%; padding:12px 14px; border:1px solid #e0e2e8; border-radius:10px;
            font-size:14px; outline:none; transition:0.2s; box-sizing:border-box; background:#f8f9fc;
        }
        .form-group input:focus {
            border-color:#5563DE; background:#fff; box-shadow:0 0 0 3px rgba(85,99,222,0.1);
        }
        .submit-btn {
            width:100%; padding:12px; background:#5563DE; color:#fff; border:none;
            border-radius:10px; font-size:15px; font-weight:600; cursor:pointer;
            transition:0.2s; margin-top:4px;
        }
        .submit-btn:hover { background:#4452c9; transform:translateY(-1px); }
        .submit-btn:active { transform:translateY(0); }
        .msg-box {
            margin-top:16px; padding:10px 14px; border-radius:8px; font-size:13px;
            text-align:center; display:none; animation:fadeIn .3s ease;
        }
        .msg-error { display:block; background:#fff2f0; color:#cf1322; border:1px solid #ffccc7; }
        .msg-success { display:block; background:#f6ffed; color:#389e0d; border:1px solid #b7eb8f; }
        @keyframes fadeIn { from{opacity:0} to{opacity:1} }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="form-card">
        <h3>🔐 密码修改</h3>
        <p class="sub">请先输入旧密码，再设置新密码</p>
        <form method="post" action="reader_repasswd_do" id="repasswdForm">
            <div class="form-group">
                <label>旧密码</label>
                <input type="password" id="oldPasswd" name="oldPasswd" placeholder="输入当前密码" autocomplete="off">
            </div>
            <div class="form-group">
                <label>新密码</label>
                <input type="password" id="newPasswd" name="newPasswd" placeholder="6-20位字母或数字">
            </div>
            <div class="form-group">
                <label>确认新密码</label>
                <input type="password" id="reNewPasswd" name="reNewPasswd" placeholder="再次输入新密码">
            </div>
            <button type="submit" class="submit-btn">确认修改</button>
            <div class="msg-box" id="tishi"></div>
        </form>
    </div>
</div>

<script>
$(document).ready(function() {
    // 实时检测两次密码是否一致
    $(document).on('keyup', '#reNewPasswd, #newPasswd', function() {
        var n = $('#newPasswd').val();
        var r = $('#reNewPasswd').val();
        var box = $('#tishi');
        if (n !== '' && r !== '' && n !== r) {
            box.text('❌ 两次输入的新密码不一致').removeClass().addClass('msg-box msg-error');
        } else if (n !== '' && r !== '' && n === r) {
            box.text('✅ 新密码一致').removeClass().addClass('msg-box msg-success');
        } else {
            box.removeClass().addClass('msg-box');
        }
    });

    $('#repasswdForm').submit(function() {
        var o = $('#oldPasswd').val().trim();
        var n = $('#newPasswd').val().trim();
        var r = $('#reNewPasswd').val().trim();
        var box = $('#tishi');
        if (o === '' || n === '' || r === '') {
            box.text('⚠️ 请填写完整').removeClass().addClass('msg-box msg-error'); return false;
        }
        if (n !== r) {
            box.text('❌ 两次输入的新密码不同').removeClass().addClass('msg-box msg-error'); return false;
        }
        if (n.length < 6) {
            box.text('⚠️ 新密码长度不能少于6位').removeClass().addClass('msg-box msg-error'); return false;
        }
        return true;
    });
});
</script>
</body>
</html>
