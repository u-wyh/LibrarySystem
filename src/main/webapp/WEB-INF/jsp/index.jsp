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
                #login {
                    height: 50%;
                    width: 28%;
                    margin-left: auto;
                    margin-right: auto;
                    margin-top: 5%;
                    display: block;
                    position: center;
                }

                .form-group {
                    margin-bottom: 0;
                }

                * {
                    padding: 0;
                    margin: 0;
                }
            </style>
        </head>

        <body background="img/timg.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;">
            <c:if test="${!empty error}">
                <script>
                    alert("${error}");
                    window.location.href = "login.html";
                </script>
            </c:if>
            <h2 style="text-align: center; color: white; font-family: '华文行楷'; font-size: 500%">图 书 馆</h2>

            <div class="panel panel-default" id="login">
                <div class="panel-heading" style="background-color: #fff">
                    <h3 class="panel-title">请登录</h3>
                </div>
                <div class="panel-body">
                    <div class="form-group">
                        <label for="id">账号</label>
                        <input type="text" class="form-control" id="id" placeholder="请输入账号">
                    </div>
                    <div class="form-group">
                        <label for="passwd">密码</label>
                        <input type="password" class="form-control" id="passwd" placeholder="请输入密码">
                    </div>
                    <div class="checkbox text-left">
                        <label>
                            <input type="checkbox" id="remember">记住密码
                        </label>
                    </div>

                    <p style="text-align: right;color: red;position: absolute" id="info"></p><br />
                    <button id="loginButton" class="btn btn-primary  btn-block">登陆
                    </button>
                    <button id="openRegister" class="btn btn-default btn-block" style="margin-top: 8px;">读者注册</button>
                </div>
            </div>

            <div class="modal fade" id="registerModal" tabindex="-1" role="dialog" aria-hidden="true">
                <div class="modal-dialog" role="document">
                    <div class="modal-content">
                        <div class="modal-header">
                            <button type="button" class="close" data-dismiss="modal"><span>&times;</span></button>
                            <h4 class="modal-title">读者注册</h4>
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
                            <p style="text-align: right;color: red;" id="registerInfo"></p>
                        </div>
                        <div class="modal-footer">
                            <button type="button" class="btn btn-default" data-dismiss="modal">取消</button>
                            <button type="button" class="btn btn-primary" id="registerButton">提交注册</button>
                        </div>
                    </div>
                </div>
            </div>

            <script>
                $("#id").keyup(
                    function () {
                        if (isNaN($("#id").val())) {
                            $("#info").text("提示:账号只能为数字");
                        }
                        else {
                            $("#info").text("");
                        }
                    }
                )
                // 记住登录信息
                function rememberLogin(username, password, checked) {
                    Cookies.set('loginStatus', {
                        username: username,
                        password: password,
                        remember: checked
                    }, { expires: 30, path: '' })
                }
                // 若选择记住登录信息，则进入页面时设置登录信息
                function setLoginStatus() {
                    var loginStatusText = Cookies.get('loginStatus')
                    if (loginStatusText) {
                        var loginStatus
                        try {
                            loginStatus = JSON.parse(loginStatusText);
                            $('#id').val(loginStatus.username);
                            $('#passwd').val(loginStatus.password);
                            $("#remember").prop('checked', true);
                        } catch (__) { }
                    }
                }

                // 设置登录信息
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
                    }
                    else if (passwd == '') {
                        $("#info").text("提示:密码不能为空");
                    }
                    else if (isNaN(id)) {
                        $("#info").text("提示:账号必须为数字");
                    }
                    else {
                        $.ajax({
                            type: "POST",
                            url: "api/loginCheck",
                            data: {
                                id: id,
                                passwd: passwd
                            },
                            dataType: "json",
                            success: function (data) {
                                if (data.stateCode.trim() === "0") {
                                    $("#info").text("提示:账号或密码错误！");
                                } else if (data.stateCode.trim() === "1") {
                                    $("#info").text("提示:登陆成功，跳转中...");
                                    window.location.href = "admin_main.html";
                                } else if (data.stateCode.trim() === "2") {
                                    if (remember) {
                                        rememberLogin(id, passwd, remember);
                                    } else {
                                        Cookies.remove('loginStatus');
                                    }
                                    $("#info").text("提示:登陆成功，跳转中...");
                                    window.location.href = "reader_main.html";

                                }
                            }
                        });
                    }
                })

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
            </div>

        </body>

        </html>
