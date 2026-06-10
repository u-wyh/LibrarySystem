<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 作用：读者图书详情页，展示图书介绍与可借状态并支持借阅操作。 --%>
<html>
<head>
    <title>《 ${detail.name}》</title>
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
<div id="header"></div>
<div class="col-xs-6 col-md-offset-3" style="position: relative;top: 3%">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">《 ${detail.name}》</h3>
        </div>
        <div class="panel-body">
            <table class="table table-hover">
                <tr>
                    <th width="15%">书名</th>
                    <td>${detail.name}</td>
                </tr>
                <tr>
                    <th>作者</th>
                    <td>${detail.author}</td>
                </tr>
                <tr>
                    <th>出版社</th>
                    <td>${detail.publish}</td>
                </tr>
                <tr>
                    <th>ISBN</th>
                    <td>${detail.isbn}</td>
                </tr>
                <tr>
                    <th>简介</th>
                    <td>${detail.introduction}</td>
                </tr>
                <tr>
                    <th>语言</th>
                    <td>${detail.language}</td>
                </tr>
                <tr>
                    <th>价格</th>
                    <td>${detail.price}</td>
                </tr>
                <tr>
                    <th>出版日期</th>
                    <td>${detail.pubdate}</td>
                </tr>
                <tr>
                    <th>分类号</th>
                    <td>${detail.classId}</td>
                </tr>
                <tr>
                    <th>状态</th>
                    <td>
                        <c:choose>
                            <c:when test="${detail.status == '在馆' && detail.number > 0}">
                                <span style="color:green;font-weight:bold;">在馆</span>
                            </c:when>
                            <c:when test="${detail.number <= 0 || detail.status == '全部借出'}">
                                <span style="color:red;font-weight:bold;">借出</span>
                            </c:when>
                            <c:otherwise>${detail.status}</c:otherwise>
                        </c:choose>
                    </td>
                </tr>
                <tr>
                    <th>馆藏位置</th>
                    <td>${detail.location}</td>
                </tr>
                <tr>
                    <th>书架编号</th>
                    <td>${detail.shelfNo}</td>
                </tr>
                <tr>
                    <th>可借数量</th>
                    <td>${detail.number}</td>
                </tr>
                </tbody>
            </table>
        </div>
        <div class="panel-footer">
            <c:choose>
                <c:when test="${detail.number > 0}">
                    <a href="lendbook.html?bookId=${detail.bookId}" class="btn btn-success btn-block">借阅此书</a>
                </c:when>
                <c:otherwise>
                    <button type="button" id="btnReserve" class="btn btn-warning btn-block" data-book-id="${detail.bookId}"
                            data-book-name="${detail.name}">预约此书</button>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <script>
        $(document).ready(function() {
            // 预约按钮点击事件
            $('#btnReserve').click(function() {
                var bookId = $(this).data('book-id');
                var bookName = $(this).data('book-name');

                $.ajax({
                    url: '${pageContext.request.contextPath}/reservation/add.html',
                    type: 'POST',
                    data: { bookId: bookId },
                    dataType: 'json',
                    success: function(response) {
                        if (response.ok) {
                            alert('预约成功！排队序号：' + response.queueNo);
                            // 预约成功后刷新页面以更新状态
                            location.reload();
                        } else {
                            alert('预约失败：' + response.msg);
                        }
                    },
                    error: function() {
                        alert('预约请求失败，请稍后重试');
                    }
                });
            });
        });
    </script>

</body>
</html>
