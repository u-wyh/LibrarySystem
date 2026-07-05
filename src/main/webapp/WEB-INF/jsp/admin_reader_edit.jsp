<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%-- 作用：管理员编辑读者页，用于更新读者档案与账户信息。 --%>
<html>
<head>
    <title>编辑读者 ${readerInfo.readerId}</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
    </script>
    <style>
        body {
            background: #f4f8ff;
            margin: 0;
            padding-top: 80px;
            font-family: "Times New Roman", "SimSun", "宋体", serif;
        }
        .panel-wrap { padding-top: 60px; }
    </style>
</head>
<body>
<div id="header"></div>

<div class="col-xs-12 col-md-6 col-md-offset-3 panel-wrap">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">编辑读者 ${readerInfo.readerId}</h3>
        </div>
        <div class="panel-body">
            <form action="reader_edit_do.html?readerId=${readerInfo.readerId}" method="post" id="readeredit">
                <div class="input-group" style="padding-top: 12px;">
                    <span class="input-group-addon">姓名</span>
                    <input type="text" class="form-control" name="name" id="name" value="${readerInfo.name}">
                </div>
                <div class="input-group" style="padding-top: 12px;">
                    <span class="input-group-addon">性别</span>
                    <input type="text" class="form-control" name="sex" id="sex" value="${readerInfo.sex}">
                </div>
                <div class="input-group" style="padding-top: 12px;">
                    <span class="input-group-addon">类型</span>
                    <select class="form-control" name="readerType" id="readerType">
                        <option value="学生" ${readerInfo.readerType == '学生' ? 'selected' : ''}>学生</option>
                        <option value="老师" ${readerInfo.readerType == '老师' ? 'selected' : ''}>老师</option>
                    </select>
                </div>
                <div class="input-group" style="padding-top: 12px;">
                    <span class="input-group-addon">出生日期</span>
                    <input type="date" class="form-control" name="birth" id="birth" value="${readerInfo.birth}">
                </div>
                <div class="input-group" style="padding-top: 12px;">
                    <span class="input-group-addon">地址</span>
                    <input type="text" class="form-control" name="address" id="address" value="${readerInfo.address}">
                </div>
                <div class="input-group" style="padding-top: 12px;">
                    <span class="input-group-addon">学号/工号</span>
                    <input type="text" class="form-control" name="readerNo" id="readerNo" value="${readerInfo.readerNo}" placeholder="学生0开头8位，老师1开头8位">
                </div>
                <div style="padding-top: 16px;">
                    <input type="submit" value="保存" class="btn btn-success btn-sm">
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    $("#readeredit").submit(function () {
        var readerType = $("#readerType").val();
        var readerNo = $("#readerNo").val().trim();
        if ($("#name").val().trim() === '' ||
            $("#sex").val().trim() === '' ||
            $("#birth").val().trim() === '' ||
            $("#address").val().trim() === '' ||
            readerNo === '') {
            alert("请填写完整信息");
            return false;
        }
        var rule = readerType === "老师" ? /^1\d{7}$/ : /^0\d{7}$/;
        if (!rule.test(readerNo)) {
            alert("学号/工号格式不正确：8位数字，学生0开头，老师1开头");
            return false;
        }
        return true;
    });
</script>

</body>
</html>
