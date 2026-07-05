<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>罚金处理 - 图书管理系统</title>
    <link href="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <%@ include file="librarian_header.jsp" %>

    <div class="container" style="margin-top: 80px;">
        <div class="row">
            <div class="col-md-12">
                <div class="panel panel-default">
                    <div class="panel-heading">
                        <h3 class="panel-title">罚金处理</h3>
                    </div>
                    <div class="panel-body">
                        <ul class="nav nav-tabs">
                            <li class="active"><a href="#unpaid" data-toggle="tab">未缴纳</a></li>
                            <li><a href="#paid" data-toggle="tab">已缴纳</a></li>
                            <li><a href="#waived" data-toggle="tab">已减免</a></li>
                        </ul>

                        <div class="tab-content">
                            <div class="tab-pane active" id="unpaid">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>罚单号</th>
                                            <th>读者</th>
                                            <th>罚金金额</th>
                                            <th>罚款原因</th>
                                            <th>罚款时间</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="6" class="text-center">暂无未缴纳罚单</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                            <div class="tab-pane" id="paid">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>罚单号</th>
                                            <th>读者</th>
                                            <th>罚金金额</th>
                                            <th>罚款原因</th>
                                            <th>罚款时间</th>
                                            <th>缴纳时间</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="6" class="text-center">暂无已缴纳罚单</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                            <div class="tab-pane" id="waived">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>罚单号</th>
                                            <th>读者</th>
                                            <th>罚金金额</th>
                                            <th>罚款原因</th>
                                            <th>减免原因</th>
                                            <th>操作人</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="6" class="text-center">暂无已减免罚单</td>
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