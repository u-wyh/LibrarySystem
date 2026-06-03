<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>荐购审核 - 图书管理系统</title>
    <link href="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <%@ include file="librarian_header.jsp" %>

    <div class="container" style="margin-top: 80px;">
        <div class="row">
            <div class="col-md-12">
                <div class="panel panel-default">
                    <div class="panel-heading">
                        <h3 class="panel-title">图书荐购审核</h3>
                    </div>
                    <div class="panel-body">
                        <ul class="nav nav-tabs">
                            <li class="active"><a href="#pending" data-toggle="tab">待审核</a></li>
                            <li><a href="#approved" data-toggle="tab">已通过</a></li>
                            <li><a href="#rejected" data-toggle="tab">已驳回</a></li>
                        </ul>

                        <div class="tab-content">
                            <div class="tab-pane active" id="pending">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>荐购编号</th>
                                            <th>图书名称</th>
                                            <th>ISBN</th>
                                            <th>作者</th>
                                            <th>推荐人</th>
                                            <th>推荐理由</th>
                                            <th>提交时间</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="8" class="text-center">暂无待审核荐购</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                            <div class="tab-pane" id="approved">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>荐购编号</th>
                                            <th>图书名称</th>
                                            <th>ISBN</th>
                                            <th>作者</th>
                                            <th>推荐人</th>
                                            <th>审核通过时间</th>
                                            <th>审核人</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="7" class="text-center">暂无已通过荐购</td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                            <div class="tab-pane" id="rejected">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>荐购编号</th>
                                            <th>图书名称</th>
                                            <th>ISBN</th>
                                            <th>作者</th>
                                            <th>推荐人</th>
                                            <th>驳回原因</th>
                                            <th>审核人</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <tr>
                                            <td colspan="7" class="text-center">暂无已驳回荐购</td>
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