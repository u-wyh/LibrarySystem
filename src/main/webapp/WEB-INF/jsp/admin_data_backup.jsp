<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>数据备份 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
        var ctx = '${pageContext.request.contextPath}';

        function backupDatabase() {
            if (!confirm('确定要创建数据备份吗？这可能需要一些时间。')) return;
            var btn = $('#btnBackup').prop('disabled', true).text('备份中...');
            $.post(ctx + '/admin_data_backup_do.html', {}, function (res) {
                alert(res.msg);
                btn.prop('disabled', false).text('创建备份');
                if (res.stateCode === 1) location.reload();
            }).fail(function () {
                alert('请求失败');
                btn.prop('disabled', false).text('创建备份');
            });
        }

        function restoreDatabase() {
            var filename = $('#restoreFile').val();
            if (!filename) { alert('请从下拉框选择要恢复的备份文件'); return; }
            if (!confirm('警告：恢复数据将覆盖现有数据库！确定要继续吗？')) return;
            var btn = $('#btnRestore').prop('disabled', true).text('恢复中...');
            $.post(ctx + '/admin_data_restore_do.html', { filename: filename }, function (res) {
                alert(res.msg);
                btn.prop('disabled', false).text('恢复数据');
            }).fail(function () {
                alert('请求失败');
                btn.prop('disabled', false).text('恢复数据');
            });
        }

        function downloadFile(filename) {
            location.href = ctx + '/admin_data_backup_download.html?filename=' + encodeURIComponent(filename);
        }

        function deleteFile(filename) {
            if (!confirm('确定要删除备份文件 ' + filename + ' 吗？')) return;
            $.post(ctx + '/admin_data_backup_delete.html', { filename: filename }, function (res) {
                alert(res.msg); if (res.stateCode === 1) location.reload();
            }).fail(function () { alert('请求失败'); });
        }
    </script>
</head>
<body style="margin: 0; padding-top: 80px;">
    <div id="header"></div>

    <div class="container">
        <div class="row" style="margin-top: 30px;">
            <div class="col-md-12">
                <div class="panel panel-primary">
                    <div class="panel-heading">
                        <h3 class="panel-title">数据备份与恢复</h3>
                    </div>
                    <div class="panel-body">
                        <p class="text-muted">备份目录：<code>${backupDir}</code></p>

                        <div class="row">
                            <div class="col-md-6">
                                <div class="panel panel-success">
                                    <div class="panel-heading">
                                        <h4 class="panel-title">数据备份</h4>
                                    </div>
                                    <div class="panel-body">
                                        <p>创建数据库完整备份，包含所有表数据和结构。</p>
                                        <button id="btnBackup" class="btn btn-success btn-lg" onclick="backupDatabase()">
                                            <span class="glyphicon glyphicon-download-alt"></span> 创建备份
                                        </button>
                                        <p class="text-muted" style="margin-top: 15px;">上次备份时间：${lastBackupTime}</p>
                                    </div>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <div class="panel panel-warning">
                                    <div class="panel-heading">
                                        <h4 class="panel-title">数据恢复</h4>
                                    </div>
                                    <div class="panel-body">
                                        <p>从备份文件恢复数据库。注意：此操作将覆盖现有数据！</p>
                                        <div class="form-group">
                                            <label>选择备份文件</label>
                                            <select class="form-control" id="restoreFile">
                                                <option value="">-- 请选择 --</option>
                                                <c:forEach items="${backupFiles}" var="f">
                                                    <option value="${f.filename}">${f.filename} (${f.sizeReadable})</option>
                                                </c:forEach>
                                            </select>
                                        </div>
                                        <button id="btnRestore" class="btn btn-warning btn-lg" onclick="restoreDatabase()">
                                            <span class="glyphicon glyphicon-upload"></span> 恢复数据
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="row" style="margin-top: 30px;">
                            <div class="col-md-12">
                                <div class="panel panel-info">
                                    <div class="panel-heading">
                                        <h4 class="panel-title">备份文件列表</h4>
                                    </div>
                                    <div class="panel-body">
                                        <table class="table table-striped">
                                            <thead>
                                                <tr>
                                                    <th>文件名</th>
                                                    <th>备份时间</th>
                                                    <th>文件大小</th>
                                                    <th>操作</th>
                                                </tr>
                                            </thead>
                                            <tbody>
                                                <c:forEach items="${backupFiles}" var="f">
                                                    <tr>
                                                        <td><code>${f.filename}</code></td>
                                                        <td>${f.lastModified}</td>
                                                        <td>${f.sizeReadable}</td>
                                                        <td>
                                                            <button class="btn btn-sm btn-info" onclick="downloadFile('${f.filename}')">下载</button>
                                                            <button class="btn btn-sm btn-danger" onclick="deleteFile('${f.filename}')">删除</button>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                                <c:if test="${empty backupFiles}">
                                                    <tr><td colspan="4" class="text-center">暂无备份文件</td></tr>
                                                </c:if>
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

</body>
</html>
