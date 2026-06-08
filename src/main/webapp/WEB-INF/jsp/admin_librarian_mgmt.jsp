<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>馆员管理 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });

        var ctx = '${pageContext.request.contextPath}';
        function reloadPage() { location.reload(); }

        function addLibrarian() {
            var data = {
                name:       $('#addLibForm [name="name"]').val().trim(),
                employeeNo: $('#addLibForm [name="employeeNo"]').val().trim(),
                password:   $('#addLibForm [name="password"]').val(),
                phone:      $('#addLibForm [name="phone"]').val().trim(),
                email:      $('#addLibForm [name="email"]').val().trim(),
                roleId:     $('#addLibForm [name="roleId"]').val(),
                status:     $('#addLibForm [name="status"]').val()
            };
            if (!data.name || !data.employeeNo || !data.password) {
                alert('姓名/工号/密码为必填项'); return;
            }
            $.post(ctx + '/admin_librarian_add.html', data, function (res) {
                alert(res.msg); if (res.stateCode === 1) reloadPage();
            }).fail(function () { alert('请求失败'); });
        }

        function openEditModal(libId) {
            $.getJSON(ctx + '/admin_librarian_get.html', { libId: libId }, function (res) {
                if (res.stateCode !== 1) { alert(res.msg); return; }
                var lib = res.librarian;
                $('#editLibForm [name="libId"]').val(lib.libId);
                $('#editLibForm [name="name"]').val(lib.name);
                $('#editLibForm [name="phone"]').val(lib.phone || '');
                $('#editLibForm [name="email"]').val(lib.email || '');
                $('#editLibForm [name="roleId"]').val(lib.roleId || 2);
                $('#editLibForm [name="password"]').val('');
                $('#editLibrarianModal').modal('show');
            });
        }

        function editLibrarian() {
            var data = {
                libId:   $('#editLibForm [name="libId"]').val(),
                name:    $('#editLibForm [name="name"]').val().trim(),
                phone:   $('#editLibForm [name="phone"]').val().trim(),
                email:   $('#editLibForm [name="email"]').val().trim(),
                roleId:  $('#editLibForm [name="roleId"]').val(),
                password:$('#editLibForm [name="password"]').val()
            };
            $.post(ctx + '/admin_librarian_edit.html', data, function (res) {
                alert(res.msg); if (res.stateCode === 1) reloadPage();
            }).fail(function () { alert('请求失败'); });
        }

        function deleteLibrarian(libId) {
            if (!confirm('确定要删除该馆员吗？')) return;
            $.post(ctx + '/admin_librarian_delete.html', { libId: libId }, function (res) {
                alert(res.msg); if (res.stateCode === 1) reloadPage();
            }).fail(function () { alert('请求失败'); });
        }

        function toggleStatus(libId, currentStatus) {
            var next = currentStatus === 1 ? 0 : 1;
            var label = next === 1 ? '启用' : '禁用';
            if (!confirm('确定要' + label + '该馆员吗？')) return;
            $.post(ctx + '/admin_librarian_status.html', { libId: libId, status: next }, function (res) {
                alert(res.msg); if (res.stateCode === 1) reloadPage();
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
                        <h3 class="panel-title">馆员管理</h3>
                    </div>
                    <div class="panel-body">
                        <button class="btn btn-success" data-toggle="modal" data-target="#addLibrarianModal">新增馆员</button>

                        <table class="table table-striped" style="margin-top: 20px;">
                            <thead>
                                <tr>
                                    <th>馆员ID</th>
                                    <th>姓名</th>
                                    <th>工号</th>
                                    <th>角色</th>
                                    <th>手机</th>
                                    <th>邮箱</th>
                                    <th>状态</th>
                                    <th>操作</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${librarians}" var="lib">
                                    <tr>
                                        <td>${lib.libId}</td>
                                        <td>${lib.name}</td>
                                        <td>${lib.employeeNo}</td>
                                        <td>${lib.roleName}</td>
                                        <td>${lib.phone}</td>
                                        <td>${lib.email}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${lib.status == 1}">
                                                    <span class="label label-success">启用</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="label label-default">禁用</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <button class="btn btn-sm btn-primary" onclick="openEditModal(${lib.libId})">编辑</button>
                                            <button class="btn btn-sm btn-warning" onclick="toggleStatus(${lib.libId}, ${lib.status})">
                                                <c:choose><c:when test="${lib.status == 1}">禁用</c:when><c:otherwise>启用</c:otherwise></c:choose>
                                            </button>
                                            <button class="btn btn-sm btn-danger" onclick="deleteLibrarian(${lib.libId})">删除</button>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty librarians}">
                                    <tr><td colspan="8" class="text-center">暂无馆员</td></tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 新增馆员模态框 -->
    <div class="modal fade" id="addLibrarianModal" tabindex="-1" role="dialog">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal">&times;</button>
                    <h4 class="modal-title">新增馆员</h4>
                </div>
                <div class="modal-body">
                    <form id="addLibForm">
                        <div class="form-group">
                            <label>姓名 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" name="name" required>
                        </div>
                        <div class="form-group">
                            <label>工号 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" name="employeeNo" placeholder="8位数字，1开头" pattern="^1\d{7}$" required>
                            <small class="text-muted">格式：8位数字，1开头</small>
                        </div>
                        <div class="form-group">
                            <label>密码 <span class="text-danger">*</span></label>
                            <input type="password" class="form-control" name="password" required>
                        </div>
                        <div class="form-group">
                            <label>手机</label>
                            <input type="text" class="form-control" name="phone">
                        </div>
                        <div class="form-group">
                            <label>邮箱</label>
                            <input type="email" class="form-control" name="email">
                        </div>
                        <div class="form-group">
                            <label>角色</label>
                            <select class="form-control" name="roleId">
                                <c:forEach items="${roles}" var="r">
                                    <option value="${r.roleId}">${r.roleName} - ${r.roleDesc}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>状态</label>
                            <select class="form-control" name="status">
                                <option value="1">启用</option>
                                <option value="0">禁用</option>
                            </select>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">取消</button>
                    <button type="button" class="btn btn-primary" onclick="addLibrarian()">保存</button>
                </div>
            </div>
        </div>
    </div>

    <!-- 编辑馆员模态框 -->
    <div class="modal fade" id="editLibrarianModal" tabindex="-1" role="dialog">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal">&times;</button>
                    <h4 class="modal-title">编辑馆员</h4>
                </div>
                <div class="modal-body">
                    <form id="editLibForm">
                        <input type="hidden" name="libId">
                        <div class="form-group">
                            <label>姓名 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" name="name" required>
                        </div>
                        <div class="form-group">
                            <label>新密码（留空表示不修改）</label>
                            <input type="password" class="form-control" name="password" placeholder="留空则不修改">
                        </div>
                        <div class="form-group">
                            <label>手机</label>
                            <input type="text" class="form-control" name="phone">
                        </div>
                        <div class="form-group">
                            <label>邮箱</label>
                            <input type="email" class="form-control" name="email">
                        </div>
                        <div class="form-group">
                            <label>角色</label>
                            <select class="form-control" name="roleId">
                                <c:forEach items="${roles}" var="r">
                                    <option value="${r.roleId}">${r.roleName} - ${r.roleDesc}</option>
                                </c:forEach>
                            </select>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">取消</button>
                    <button type="button" class="btn btn-primary" onclick="editLibrarian()">保存</button>
                </div>
            </div>
        </div>
    </div>

</body>
</html>
