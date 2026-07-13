<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 作用：系统登录首页，提供管理员和读者登录入口与身份切换。 --%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>图书馆首页</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script src="js/js.cookie.js"></script>
    <style>
        * { padding: 0; margin: 0; box-sizing: border-box; }

        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #0f0c29 0%, #302b63 50%, #24243e 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        }

        .login-wrapper {
            display: flex;
            width: 820px;
            max-width: 100%;
            min-height: 520px;
            background: rgba(255,255,255,0.95);
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.4);
            overflow: hidden;
            backdrop-filter: blur(10px);
        }

        .login-left {
            flex: 1;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 50px 36px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            color: #fff;
            position: relative;
            overflow: hidden;
        }

        .login-left::before {
            content: '';
            position: absolute;
            top: -50%;
            right: -50%;
            width: 100%;
            height: 100%;
            background: rgba(255,255,255,0.05);
            border-radius: 50%;
        }

        .login-left h1 {
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 12px;
            position: relative;
            z-index: 1;
        }

        .login-left p {
            font-size: 14px;
            opacity: 0.85;
            line-height: 1.7;
            position: relative;
            z-index: 1;
        }

        .login-left .feature-list {
            margin-top: 30px;
            position: relative;
            z-index: 1;
        }

        .login-left .feature-list div {
            display: flex;
            align-items: center;
            gap: 10px;
            margin-bottom: 14px;
            font-size: 13px;
            opacity: 0.9;
        }

        .login-left .feature-list .icon {
            width: 28px;
            height: 28px;
            background: rgba(255,255,255,0.18);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            flex-shrink: 0;
        }

        .login-right {
            width: 380px;
            padding: 48px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .login-right h2 {
            font-size: 24px;
            font-weight: 700;
            color: #1a1a2e;
            margin-bottom: 6px;
        }

        .login-right .sub {
            font-size: 13px;
            color: #999;
            margin-bottom: 28px;
        }

        .form-group {
            margin-bottom: 18px;
        }

        .form-group label {
            font-size: 13px;
            font-weight: 500;
            color: #555;
            margin-bottom: 4px;
        }

        .form-control {
            height: 42px;
            border-radius: 10px;
            border: 1px solid #e0e0e0;
            padding: 0 14px;
            font-size: 14px;
            transition: all 0.2s ease;
            box-shadow: none;
        }

        .form-control:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102,126,234,0.15);
        }

        .checkbox label {
            font-size: 13px;
            color: #888;
        }

        #info {
            color: #e74c3c;
            font-size: 12px;
            margin-top: 4px;
            min-height: 20px;
        }

        .btn-login {
            height: 44px;
            border-radius: 10px;
            border: none;
            font-size: 15px;
            font-weight: 600;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            transition: all 0.3s ease;
            box-shadow: 0 4px 16px rgba(102,126,234,0.3);
        }

        .btn-login:hover {
            transform: translateY(-1px);
            box-shadow: 0 6px 24px rgba(102,126,234,0.4);
        }

        .btn-register {
            height: 42px;
            border-radius: 10px;
            border: 1px solid #e0e0e0;
            background: #fff;
            font-size: 14px;
            color: #666;
            margin-top: 10px;
            transition: all 0.2s ease;
        }

        .btn-register:hover {
            border-color: #667eea;
            color: #667eea;
            background: #f8f9ff;
        }

        .btn-librarian {
            height: 42px;
            border-radius: 10px;
            border: 1px solid #d8dcf0;
            background: #f8f9ff;
            font-size: 14px;
            color: #4f5ec4;
            margin-top: 10px;
            transition: all 0.2s ease;
        }

        .btn-librarian:hover {
            border-color: #4f5ec4;
            color: #fff;
            background: #4f5ec4;
        }

        /* 注册弹窗美化 */
        .modal-content {
            border-radius: 16px;
            border: none;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }

        .modal-header {
            border-bottom: 1px solid #f0f0f0;
            padding: 20px 24px 16px;
        }

        .modal-header h4 {
            font-weight: 600;
            color: #1a1a2e;
        }

        .modal-body {
            padding: 20px 24px;
        }

        .modal-body .form-group {
            margin-bottom: 14px;
        }

        .modal-footer {
            border-top: 1px solid #f0f0f0;
            padding: 14px 24px;
        }

        #registerInfo {
            font-size: 12px;
            min-height: 20px;
        }

        .btn-primary {
            background: linear-gradient(135deg, #667eea, #764ba2);
            border: none;
            border-radius: 10px;
            padding: 8px 20px;
            font-weight: 500;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, #5a6fd6, #6a4192);
        }

        .btn-default {
            border-radius: 10px;
            padding: 8px 20px;
        }

        .close {
            font-size: 22px;
        }

        @media (max-width: 700px) {
            .login-wrapper { flex-direction: column; width: 400px; }
            .login-left { padding: 30px 24px; }
            .login-left .feature-list { display: none; }
            .login-right { width: 100%; padding: 36px 28px; }
        }
    </style>
</head>
<body>
    <c:if test="${!empty error}">
        <script>
            alert("${error}");
            window.location.href = "login.html";
        </script>
    </c:if>

    <div class="login-wrapper">
        <div class="login-left">
            <h1>📚 图书管理系统</h1>
            <p>上海大学图书馆<br>智能借阅 · 预约排队 · 信用体系</p>
            <div class="feature-list">
                <div><span class="icon">🔍</span> 图书检索</div>
                <div><span class="icon">📖</span> 在线借还</div>
                <div><span class="icon">📋</span> 预约排队</div>
                <div><span class="icon">⭐</span> 信用体系</div>
            </div>
        </div>
        <div class="login-right">
            <h2>欢迎回来</h2>
            <div class="sub">请登录您的账号</div>

            <div class="form-group">
                <label for="id">账号</label>
                <input type="text" class="form-control" id="id" placeholder="请输入账号">
            </div>
            <div class="form-group">
                <label for="passwd">密码</label>
                <input type="password" class="form-control" id="passwd" placeholder="请输入密码">
            </div>
            <div class="checkbox">
                <label>
                    <input type="checkbox" id="remember">记住账号
                </label>
            </div>
            <p id="info"></p>
            <button id="loginButton" class="btn btn-login btn-block">登 录</button>
            <button id="openRegister" class="btn btn-register btn-block">读者注册</button>
            <a href="${pageContext.request.contextPath}/lib/login.html" class="btn btn-librarian btn-block">馆员登录</a>
        </div>
    </div>

    <!-- 注册弹窗 -->
    <div class="modal fade" id="registerModal" tabindex="-1" role="dialog" aria-hidden="true">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal"><span>&times;</span></button>
                    <h4 class="modal-title">📝 读者注册</h4>
                </div>
                <div class="modal-body">
                    <div class="form-group">
                        <label for="regName">姓名</label>
                        <input type="text" class="form-control" id="regName" placeholder="请输入姓名">
                    </div>
                    <div class="form-group">
                        <label for="regSex">性别</label>
                        <select class="form-control" id="regSex">
                            <option value="男">男</option>
                            <option value="女">女</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="regBirth">生日</label>
                        <input type="date" class="form-control" id="regBirth">
                    </div>
                    <div class="form-group">
                        <label for="regAddress">地址</label>
                        <input type="text" class="form-control" id="regAddress" placeholder="请输入地址">
                    </div>
                    <div class="form-group">
                        <label for="regReaderNo">学号/工号</label>
                        <input type="text" class="form-control" id="regReaderNo" placeholder="请输入学号/工号（8位）">
                    </div>
                    <div class="form-group">
                        <label for="regPasswd">密码</label>
                        <input type="password" class="form-control" id="regPasswd" placeholder="请输入密码">
                    </div>
                    <p id="registerInfo"></p>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">取消</button>
                    <button type="button" class="btn btn-primary" id="registerButton">提交注册</button>
                </div>
            </div>
        </div>
    </div>

    <script>
        $("#id").keyup(function () {
            if (isNaN($("#id").val())) {
                $("#info").text("提示:账号只能为数字");
            } else {
                $("#info").text("");
            }
        });

        function rememberLogin(username, checked) {
            Cookies.set('loginStatus', {
                username: username,
                remember: checked
            }, { expires: 30, path: '' });
        }

        function setLoginStatus() {
            var loginStatusText = Cookies.get('loginStatus')
            if (loginStatusText) {
                var loginStatus;
                try {
                    loginStatus = JSON.parse(loginStatusText);
                    $('#id').val(loginStatus.username);
                    $('#passwd').val('');
                    $("#remember").prop('checked', true);
                } catch (__) { }
            }
        }

        setLoginStatus();

        $("#openRegister").click(function () {
            $("#registerInfo").text("");
            $("#registerModal").modal("show");
        });

        $("#loginButton").click(function () {
            var id = $("#id").val();
            var passwd = $("#passwd").val();
            var remember = $("#remember").prop('checked');
            if (id == '') {
                $("#info").text("提示:账号不能为空");
            } else if (passwd == '') {
                $("#info").text("提示:密码不能为空");
            } else if (isNaN(id)) {
                $("#info").text("提示:账号必须为数字");
            } else {
                $.ajax({
                    type: "POST",
                    url: "api/loginCheck",
                    data: { id: id, passwd: passwd },
                    dataType: "json",
                    success: function (data) {
                        if (data.stateCode.trim() === "0") {
                            $("#info").text("提示:账号或密码错误！");
                        } else if (data.stateCode.trim() === "1") {
                            if (remember) {
                                rememberLogin(id, remember);
                            } else {
                                Cookies.remove('loginStatus');
                            }
                            $("#info").text("提示:登陆成功，跳转中...");
                            window.location.href = "admin_main.html";
                        } else if (data.stateCode.trim() === "3") {
                            if (remember) {
                                rememberLogin(id, remember);
                            } else {
                                Cookies.remove('loginStatus');
                            }
                            $("#info").text("提示:馆员登陆成功，跳转中...");
                            window.location.href = "lib/main.html";
                        } else if (data.stateCode.trim() === "2") {
                            if (remember) {
                                rememberLogin(id, remember);
                            } else {
                                Cookies.remove('loginStatus');
                            }
                            $("#info").text("提示:登陆成功，跳转中...");
                            window.location.href = "reader_main.html";
                        }
                    }
                });
            }
        });

        $("#registerButton").click(function () {
            var name = $("#regName").val();
            var sex = $("#regSex").val();
            var birth = $("#regBirth").val();
            var address = $("#regAddress").val();
            var readerNo = $("#regReaderNo").val();
            var passwd = $("#regPasswd").val();

            if (name === '' || birth === '' || address === '' || readerNo === '' || passwd === '') {
                $("#registerInfo").text("提示:请完整填写注册信息");
                return;
            }
            if (!/^[01]\d{7}$/.test(readerNo)) {
                $("#registerInfo").text("提示:学号/工号必须是8位数字，学生0开头，老师1开头");
                return;
            }

            $.ajax({
                type: "POST",
                url: "api/registerReader",
                data: {
                    name: name,
                    sex: sex,
                    birth: birth,
                    address: address,
                    readerNo: readerNo,
                    passwd: passwd
                },
                dataType: "json",
                success: function (data) {
                    if (data.stateCode.trim() === "1") {
                        $("#registerInfo").css("color", "green").text(data.msg);
                    } else {
                        $("#registerInfo").css("color", "red").text(data.msg);
                    }
                },
                error: function () {
                    $("#registerInfo").css("color", "red").text("注册请求失败，请稍后重试");
                }
            });
        });
    </script>
</body>
</html>
