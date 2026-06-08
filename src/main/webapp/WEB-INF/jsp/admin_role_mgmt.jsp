<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>角色管理 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });

        var ctx = '${pageContext.request.contextPath}';

        function reloadPage() { location.reload(); }

        function addRole() {
            var roleName = $('#addRoleForm [name="roleName"]').val().trim();
            var roleDesc = $('#addRoleForm [name="roleDesc"]').val().trim();
            var permIds = [];
            $('#addRoleForm input[type="checkbox"]:checked').each(function () {
                permIds.push($(this).val());
            });
            if (!roleName) { alert('请输入角色名称'); return; }
            $.ajax({
                type: 'POST',
                url: ctx + '/admin_role_add.html',
                traditional: true,
                data: { roleName: roleName, roleDesc: roleDesc, permIds: permIds },
                success: function (res) { alert(res.msg); if (res.stateCode === 1) reloadPage(); },
                error: function () { alert('请求失败，请稍后重试'); }
            });
        }

        function openEditModal(roleId) {
            $.getJSON(ctx + '/admin_role_granted.html', { roleId: roleId }, function (res) {
                if (res.stateCode !== 1) { alert(res.msg); return; }
                $('#editRoleForm [name="roleId"]').val(res.role.roleId);
                $('#editRoleForm [name="roleIdDisplay"]').val(res.role.roleId);
                $('#editRoleForm [name="roleNameDisplay"]').val(res.role.roleName || '');
                $('#editRoleForm [name="roleDesc"]').val(res.role.roleDesc || '');
                $('#editRoleForm input[type="checkbox"]').prop('checked', false);
                $(res.granted).each(function () {
                    $('#editRoleForm input[value="' + this.permCode + '"]').prop('checked', true);
                });
                $('#editRoleModal').modal('show');
            });
        }

        function editRole() {
            var roleId = $('#editRoleForm [name="roleId"]').val();
            var roleDesc = $('#editRoleForm [name="roleDesc"]').val().trim();
            var permIds = [];
            $('#editRoleForm input[type="checkbox"]:checked').each(function () {
                permIds.push($(this).val());
            });
            $.ajax({
                type: 'POST',
                url: ctx + '/admin_role_edit.html',
                traditional: true,
                data: { roleId: roleId, roleDesc: roleDesc, permIds: permIds },
                success: function (res) { alert(res.msg); if (res.stateCode === 1) reloadPage(); },
                error: function () { alert('请求失败'); }
            });
        }

        function deleteRole(roleId) {
            if (!confirm('确定要删除该角色吗？此操作不可恢复。')) return;
            $.post(ctx + '/admin_role_delete.html', { roleId: roleId }, function (res) {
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
                        <h3 class="panel-title">角色管理</h3>
                    </div>
                    <div class="panel-body">
                        <button class="btn btn-success" data-toggle="modal" data-target="#addRoleModal">新增角色</button>

                        <table class="table table-striped" style="margin-top: 20px;">
                            <thead>
                                <tr>
                                    <th>角色ID</th>
                                    <th>角色名称</th>
                                    <th>角色描述</th>
                                    <th>权限数量</th>
                                    <th>操作</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach items="${roles}" var="role">
                                    <tr>
                                        <td>${role.roleId}</td>
                                        <td>${role.roleName}</td>
                                        <td>${role.roleDesc}</td>
                                        <td>${role.permissionCount}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${role.roleId <= 4}">
                                                    <span class="label label-default">系统预设</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <button class="btn btn-sm btn-primary" onclick="openEditModal(${role.roleId})">编辑</button>
                                                    <button class="btn btn-sm btn-danger" onclick="deleteRole(${role.roleId})">删除</button>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty roles}">
                                    <tr><td colspan="5" class="text-center">暂无角色</td></tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="panel panel-info">
                    <div class="panel-heading">
                        <h3 class="panel-title">权限说明</h3>
                    </div>
                    <div class="panel-body">
                        <p class="text-muted">系统预设角色（ID 1-4）不允许编辑/删除。新增角色时可以从下列权限码中勾选分配。</p>
                        <c:forEach items="${permissions}" var="p" varStatus="st">
                            <code>${p.permCode}</code>${st.last ? '' : ' · '}
                        </c:forEach>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 新增角色模态框 -->
    <div class="modal fade" id="addRoleModal" tabindex="-1" role="dialog">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal">&times;</button>
                    <h4 class="modal-title">新增角色</h4>
                </div>
                <div class="modal-body">
                    <form id="addRoleForm">
                        <div class="form-group">
                            <label>角色名称 <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" name="roleName" placeholder="请输入角色名称（如 TEST_ROLE）" required>
                        </div>
                        <div class="form-group">
                            <label>角色描述</label>
                            <input type="text" class="form-control" name="roleDesc" placeholder="请输入角色描述">
                        </div>
                        <div class="form-group">
                            <label>选择权限</label>
                            <div style="max-height: 300px; overflow-y: auto; border: 1px solid #ddd; padding: 10px; border-radius: 4px;">
                                <c:forEach items="${permissions}" var="p">
                                    <label><input type="checkbox" value="${p.permCode}"> ${p.permCode} - ${p.permName}</label><br>
                                </c:forEach>
                            </div>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">取消</button>
                    <button type="button" class="btn btn-primary" onclick="addRole()">保存</button>
                </div>
            </div>
        </div>
    </div>

    <!-- 编辑角色模态框 -->
    <div class="modal fade" id="editRoleModal" tabindex="-1" role="dialog">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal">&times;</button>
                    <h4 class="modal-title">编辑角色</h4>
                </div>
                <div class="modal-body">
                    <form id="editRoleForm">
                        <input type="hidden" name="roleId">
                        <div class="form-group">
                            <label>角色ID</label>
                            <input type="text" class="form-control" name="roleIdDisplay" disabled>
                        </div>
                        <div class="form-group">
                            <label>角色名称</label>
                            <input type="text" class="form-control" name="roleNameDisplay" disabled>
                        </div>
                        <div class="form-group">
                            <label>角色描述</label>
                            <input type="text" class="form-control" name="roleDesc">
                        </div>
                        <div class="form-group">
                            <label>选择权限</label>
                            <div style="max-height: 300px; overflow-y: auto; border: 1px solid #ddd; padding: 10px; border-radius: 4px;">
                                <c:forEach items="${permissions}" var="p">
                                    <label><input type="checkbox" value="${p.permCode}"> ${p.permCode} - ${p.permName}</label><br>
                                </c:forEach>
                            </div>
                        </div>
                    </form>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">取消</button>
                    <button type="button" class="btn btn-primary" onclick="editRole()">保存</button>
                </div>
            </div>
        </div>
    </div>

</body>
</html>
