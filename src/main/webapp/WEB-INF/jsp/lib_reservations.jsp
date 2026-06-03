<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>预约审核 - 图书管理系统</title>
    <link href="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <%@ include file="librarian_header.jsp" %>

    <div class="container" style="margin-top: 80px;">
        <div class="row">
            <div class="col-md-12">
                <div class="panel panel-default">
                    <div class="panel-heading">
                        <h3 class="panel-title">预约审核列表</h3>
                    </div>
                    <div class="panel-body">
                        <ul class="nav nav-tabs">
                            <li class="active"><a href="#pending" data-toggle="tab">待锁定</a></li>
                            <li><a href="#locked" data-toggle="tab">已锁定</a></li>
                            <li><a href="#completed" data-toggle="tab">已完成</a></li>
                        </ul>

                        <div class="tab-content">
                            <div class="tab-pane active" id="pending">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>排队序号</th>
                                            <th>图书名称</th>
                                            <th>读者</th>
                                            <th>预约时间</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="5" class="text-center">暂无数据</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                            <div class="tab-pane" id="locked">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>图书名称</th>
                                            <th>读者</th>
                                            <th>锁定时间</th>
                                            <th>有效期至</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="5" class="text-center">暂无数据</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                            <div class="tab-pane" id="completed">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>图书名称</th>
                                            <th>读者</th>
                                            <th>完成时间</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="3" class="text-center">暂无数据</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.3.1/jquery.min.js"></script>
    <script src="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/js/bootstrap.min.js"></script>
</body>
</html>