<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>濞ｈ濮炵拠鏄忊偓?/title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js" ></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        })
    </script>
</head>
<body background="static/img/school.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<div id="header"></div>
<div class="col-xs-6 col-md-offset-3" style="padding-top: 100px;position: relative">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">濞ｈ濮炵拠鏄忊偓?/h3>
        </div>
        <div class="panel-body">
            <form action="reader_add_do.html" method="post" id="readeredit" >
                <div class="input-group" style="padding-top: 20px;">
                    <span  class="input-group-addon">鐎靛棛鐖?/span>
                    <input  type="password" class="form-control" name="password" id="password" ">
                </div>
                <div class="input-group" style="padding-top: 20px;">
                    <span class="input-group-addon">婵挸鎮?/span>
                    <input type="text" class="form-control" name="name" id="name"  >
                </div>
                <div class="input-group" style="padding-top: 20px;">
                    <span  class="input-group-addon">閹冨焼</span>
                    <input type="text" class="form-control" name="sex" id="sex" >
                </div>
                <div class="input-group" style="padding-top: 20px;">
                    <span class="input-group-addon">鍑虹敓鏃ユ湡</span>
                    <input type="date" class="form-control" name="birth" id="birth"  >
                </div>
                <div class="input-group" style="padding-top: 20px;">
                    <span  class="input-group-addon">閸︽澘娼?/span>
                    <input type="text" class="form-control" name="address" id="address"  >
                </div>
                <div class="input-group" style="padding-top: 20px;">
                    <span class="input-group-addon">閻絻鐦?/span>
                    <input type="text" class="form-control" name="phone" id="phone"  >
                </div>
                <input style="align-items: center" type="submit" value="濞ｈ濮? class="btn btn-success btn-sm"
                       class="text-left">
                <script>
                    function mySubmit(flag){
                        return flag;
                    }
                    $("#readeredit").submit(function () {
                        if($("#password").val()==''||$("#name").val()==''||$("#sex").val()==''||$("#birth").val()==''||$("#address").val()==''||$("#phone").val()==''){
                            alert("鐠囧嘲锝為崗銉ョ暚閺佺顕伴懓鍛繆閹垽绱?);
                            return mySubmit(false);
                        }
                    })
                </script>
            </form>
        </div>
    </div>

</div>

</body>
</html>


