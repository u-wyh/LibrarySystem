<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 作用：管理员编辑图书页，用于修改指定图书信息和库存字段。 --%>
<html>
<head>
    <title>编辑《 ${detail.name}》</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js" ></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        })
    </script>
</head>
<body background="../../static/img/book2.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">

<div id="header" style="padding-bottom: 80px"></div>

<div class="col-xs-6 col-md-offset-3" style="position: relative;">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">编辑《 ${detail.name}》</h3>
        </div>
        <div class="panel-body">
            <form action="book_edit_do.html?bookId=${detail.bookId}" method="post" id="addbook" >

                <div class="input-group">
                    <span  class="input-group-addon">书名</span>
                    <input type="text" class="form-control" name="name" id="name" value="${detail.name}">
                </div>
                <div class="input-group">
                    <span class="input-group-addon">作者</span>
                    <input type="text" class="form-control" name="author" id="author" value="${detail.author}" >
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">出版社</span>
                    <input type="text" class="form-control" name="publish" id="publish"  value="${detail.publish}" >
                </div>
                <div class="input-group">
                    <span class="input-group-addon">ISBN</span>
                    <input type="text" class="form-control" name="isbn" id="isbn"  value="${detail.isbn}" >
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">简介</span>
                    <input type="text" class="form-control" name="introduction" id="introduction"  value="${detail.introduction}" >
                </div>
                <div class="input-group">
                    <span class="input-group-addon">语言</span>
                    <input type="text" class="form-control" name="language" id="language" value="${detail.language}" >
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">价格</span>
                    <input type="text" class="form-control" name="price"  id="price" value="${detail.price}">
                </div>
                <div class="input-group">
                    <span class="input-group-addon">出版日期</span>
                    <input type="date" class="form-control" name="pubstr" id="pubstr" value="${detail.pubdate}">
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">分类号</span>
                    <input type="text" class="form-control" name="classId" id="classId" value="${detail.classId}">
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">状态</span>
                    <select class="form-control" name="status" id="status">
                        <option value="在馆" ${detail.status == '在馆' ? 'selected' : ''}>在馆</option>
                        <option value="借出" ${detail.status == '借出' ? 'selected' : ''}>借出</option>
                        <option value="全部借出" ${detail.status == '全部借出' ? 'selected' : ''}>全部借出</option>
                        <option value="破损" ${detail.status == '破损' ? 'selected' : ''}>破损</option>
                        <option value="遗失" ${detail.status == '遗失' ? 'selected' : ''}>遗失</option>
                    </select>
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">馆藏位置</span>
                    <input type="text" class="form-control" name="location" id="location" value="${detail.location}">
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">书架编号</span>
                    <input type="text" class="form-control" name="shelfNo" id="shelfNo" value="${detail.shelfNo}">
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">总库存</span>
                    <input type="text" class="form-control" name="totalStock" id="totalStock" value="${detail.totalStock}">
                </div>
                <div class="input-group">
                    <span  class="input-group-addon">可借数量</span>
                    <input type="text" class="form-control" name="number"  id="number" value="${detail.number}">
                </div>
                <input type="submit" value="确定" class="btn btn-success btn-sm" class="text-left">
                <script>
                    $("#addbook").submit(function () {
                        if($("#name").val()==''||$("#author").val()==''||$("#publish").val()==''||$("#isbn").val()==''||$("#introduction").val()==''||$("#language").val()==''||$("#price").val()==''||$("#pubstr").val()==''||$("#classId").val()==''||$("#number").val()==''){
                            alert("请填入完整图书信息！");
                            return false;
                        }
                    })
                </script>
            </form>
        </div>
    </div>

</div>

</body>
</html>
