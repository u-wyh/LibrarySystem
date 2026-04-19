<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%-- 作用：读者资料编辑页，允许读者修改个人联系方式等资料。 --%>
<html>
<head>
    <title>修改信息</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () { $('#header').load('reader_header.html'); });
    </script>
    <style>
        body { background: #f4f8ff; margin: 0; padding-top: 80px; font-family: "Times New Roman", "SimSun", "宋体", serif; }
        .wrap { max-width: 720px; margin: 40px auto; padding: 0 20px; }
        .card-box { background: #fff; border-radius: 14px; box-shadow: 0 12px 28px rgba(18,33,60,.10); padding: 24px; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="wrap">
    <div class="card-box">
        <h3>信息修改</h3>
        <form action="reader_edit_do_r.html" method="post" id="editForm">
            <div class="form-group">
                <label>读者证号</label>
                <input type="text" readonly class="form-control" value="${readerinfo.readerId}">
            </div>
            <div class="form-group">
                <label>姓名</label>
                <input type="text" class="form-control" name="name" id="name" value="${readerinfo.name}">
            </div>
            <div class="form-group">
                <label>性别</label>
                <input type="text" class="form-control" name="sex" id="sex" value="${readerinfo.sex}">
            </div>
            <div class="form-group">
                <label>读者类型</label>
                <input type="text" class="form-control" value="${readerinfo.readerType}" readonly>
            </div>
            <div class="form-group">
                <label>学号/工号</label>
                <input type="text" class="form-control" name="readerNo" id="readerNo" value="${readerinfo.readerNo}" placeholder="学生0开头8位，老师1开头8位">
            </div>
            <div class="form-group">
                <label>生日</label>
                <input type="date" class="form-control" name="birth" id="birth" value="${readerinfo.birth}">
            </div>
            <div class="form-group">
                <label>地址</label>
                <input type="text" class="form-control" name="address" id="address" value="${readerinfo.address}">
            </div>
            <button type="submit" class="btn btn-primary">保存</button>
        </form>
    </div>
</div>
<script>
    $("#editForm").submit(function() {
        var readerNo = $("#readerNo").val().trim();
        if ($("#name").val().trim()==='' || $("#sex").val().trim()==='' || $("#birth").val().trim()==='' || $("#address").val().trim()==='' || readerNo==='') {
            alert("请填写完整信息");
            return false;
        }
        if (!/^[01]\d{7}$/.test(readerNo)) {
            alert("学号/工号格式不正确：8位数字，学生0开头，老师1开头");
            return false;
        }
        return true;
    });
</script>
</body>
</html>
