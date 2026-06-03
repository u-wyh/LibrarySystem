<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>图书盘点 - 图书管理系统</title>
    <link href="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <%@ include file="librarian_header.jsp" %>

    <div class="container" style="margin-top: 80px;">
        <div class="row">
            <div class="col-md-12">
                <div class="panel panel-default">
                    <div class="panel-heading">
                        <h3 class="panel-title">图书盘点</h3>
                    </div>
                    <div class="panel-body">
                        <div class="row" style="margin-bottom: 20px;">
                            <div class="col-md-12">
                                <div class="input-group">
                                    <input type="text" class="form-control" id="bookIdInput" placeholder="输入图书编号进行盘点...">
                                    <span class="input-group-btn">
                                        <button class="btn btn-primary" type="button" onclick="checkBook()">盘点</button>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-12">
                                <div class="table-responsive">
                                    <table class="table table-striped">
                                        <thead>
                                            <tr>
                                                <th>图书编号</th>
                                                <th>图书名称</th>
                                                <th>当前状态</th>
                                                <th>馆藏位置</th>
                                                <th>盘点状态</th>
                                                <th>操作</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <tr>
                                                <td colspan="6" class="text-center">请输入图书编号开始盘点</td>
                                            </tr>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <div class="row" style="margin-top: 20px;">
                            <div class="col-md-12">
                                <h4>快速操作</h4>
                                <button class="btn btn-warning" onclick="markAsDamage()">标记破损</button>
                                <button class="btn btn-danger" onclick="markAsLost()">标记遗失</button>
                                <button class="btn btn-success" onclick="markAsAvailable()">标记在馆</button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.3.1/jquery.min.js"></script>
    <script src="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/js/bootstrap.min.js"></script>
    <script>
        function checkBook() {
            var bookId = $('#bookIdInput').val();
            if (bookId) {
                // TODO: 实现图书盘点逻辑
                alert('盘点图书ID: ' + bookId);
            }
        }

        function markAsDamage() {
            // TODO: 实现破损标记
            alert('请先选择要标记的图书');
        }

        function markAsLost() {
            // TODO: 实现遗失标记
            alert('请先选择要标记的图书');
        }

        function markAsAvailable() {
            // TODO: 实现在馆标记
            alert('请先选择要标记的图书');
        }
    </script>
</body>
</html>