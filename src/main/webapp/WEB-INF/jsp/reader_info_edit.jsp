<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
    </script>
</head>
<body background="static/img/lizhi.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<div id="header" style="padding-bottom: 80px"></div>

<div style="max-width: 600px; margin: 40px auto; padding: 0 20px;">
    <div class="glass-card">
        <div class="card-header">
            <h2 class="card-title">信息修改</h2>
        </div>
        <div class="card-body">
            <form action="reader_edit_do_r.html" method="post" id="editForm">
                <div class="form-group">
                    <label class="form-label">读者证号</label>
                    <input type="text" readonly="readonly" class="form-input" name="readerId" id="readerId" value="${readerinfo.readerId}">
                </div>
                <div class="form-group">
                    <label class="form-label">姓名</label>
                    <input type="text" class="form-input" name="name" id="name" value="${readerinfo.name}" placeholder="请输入姓名">
                </div>
                <div class="form-group">
                    <label class="form-label">性别</label>
                    <input type="text" class="form-input" name="sex" id="sex" value="${readerinfo.sex}" placeholder="请输入性别">
                </div>
                <div class="form-group">
                    <label class="form-label">生日</label>
                    <input type="text" class="form-input" name="birth" id="birth" value="${readerinfo.birth}" placeholder="YYYY-MM-DD">
                </div>
                <div class="form-group">
                    <label class="form-label">地址</label>
                    <input type="text" class="form-input" name="address" id="address" value="${readerinfo.address}" placeholder="请输入地址">
                </div>
                <div class="form-group">
                    <label class="form-label">电话</label>
                    <input type="text" class="form-input" name="phone" id="phone" value="${readerinfo.phone}" placeholder="请输入电话">
                </div>
                <div class="form-footer">
                    <button type="submit" class="submit-btn">确定修改</button>
                </div>
            </form>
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
    
    .form-group {
        margin-bottom: 25px;
    }
    
    .form-label {
        display: block;
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 15px;
        color: rgba(255, 255, 255, 0.7);
        font-weight: 500;
        margin-bottom: 10px;
        letter-spacing: 0.5px;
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
        transition: all 0.3s ease;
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
    
    .form-input:read-only {
        background: rgba(255, 255, 255, 0.05);
        cursor: not-allowed;
        opacity: 0.7;
    }
    
    .form-footer {
        padding-top: 20px;
        text-align: center;
    }
    
    .submit-btn {
        display: inline-block;
        padding: 14px 50px;
        background: linear-gradient(135deg, rgba(37, 198, 252, 0.9) 0%, rgba(37, 198, 252, 0.7) 100%);
        border: 1px solid rgba(37, 198, 252, 0.3);
        border-radius: 25px;
        color: #ffffff;
        font-size: 16px;
        font-weight: 600;
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        box-shadow: 0 4px 12px rgba(37, 198, 252, 0.2);
        cursor: pointer;
        margin-top: 10px;
    }
    
    .submit-btn:hover {
        transform: translateY(-2px) scale(1.02);
        background: linear-gradient(135deg, rgba(37, 198, 252, 1) 0%, rgba(37, 198, 252, 0.8) 100%);
        box-shadow: 0 6px 20px rgba(37, 198, 252, 0.3);
    }
    
    .submit-btn:active {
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

<script>
    $(document).ready(function() {
        $("#editForm").submit(function() {
            var name = $("#name").val().trim();
            var sex = $("#sex").val().trim();
            var birth = $("#birth").val().trim();
            var address = $("#address").val().trim();
            var phone = $("#phone").val().trim();
            
            if(name === '' || sex === '' || birth === '' || address === '' || phone === '') {
                alert("请填入完整信息！");
                return false;
            }
            return true;
        });
    });
</script>

</body>
</html>
