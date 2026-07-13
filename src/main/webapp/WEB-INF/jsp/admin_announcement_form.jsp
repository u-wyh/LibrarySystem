<%-- 作用：管理员公告新增与编辑表单。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <title>${formMode == 'add' ? '新增公告' : '编辑公告'}</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('admin_header.html'); });</script>
    <style>
        body {
            background: #eef3f8;
            padding-top: 96px;
            color: #263445;
        }
        .page-wrap {
            width: 900px;
            margin: 0 auto 44px;
        }
        .page-title {
            margin-bottom: 18px;
        }
        .page-title h3 {
            margin: 0;
            font-size: 24px;
            font-weight: 600;
        }
        .page-title p {
            margin: 6px 0 0;
            color: #7b8794;
        }
        .form-card {
            background: #fff;
            border: 1px solid #dfe7ef;
            border-radius: 8px;
            box-shadow: 0 8px 24px rgba(38, 52, 69, 0.08);
            padding: 28px 32px;
        }
        .form-group label {
            color: #344456;
            font-weight: 600;
            margin-bottom: 8px;
        }
        .form-control {
            border-color: #d9e2ec;
            border-radius: 5px;
            box-shadow: none;
        }
        .form-control:focus {
            border-color: #25a9e0;
            box-shadow: 0 0 0 3px rgba(37, 169, 224, 0.14);
        }
        textarea {
            resize: vertical;
            min-height: 240px;
            line-height: 1.7;
        }
        .target-box {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        .target-box label {
            margin: 0;
            padding: 9px 14px;
            border: 1px solid #d9e2ec;
            border-radius: 18px;
            background: #f8fbfd;
            font-weight: 500;
            color: #344456;
            cursor: pointer;
        }
        .target-box input {
            margin-right: 6px;
        }
        .form-actions {
            display: flex;
            gap: 10px;
            align-items: center;
            padding-top: 8px;
        }
        .form-actions .btn {
            border-radius: 4px;
            padding: 9px 18px;
            font-weight: 600;
        }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="page-title">
        <h3>${formMode == 'add' ? '新增公告' : '编辑公告'}</h3>
        <p>选择发送对象后，可以先存为草稿，也可以直接发布给对应用户。</p>
    </div>
    <div class="form-card">
            <form method="post" action="${formMode == 'add' ? 'admin_announcement_add_do.html' : 'admin_announcement_edit_do.html'}">
                <c:if test="${formMode == 'edit'}">
                    <input type="hidden" name="annId" value="${announcement.annId}">
                </c:if>
                <div class="form-group">
                    <label>公告标题</label>
                    <input type="text" name="title" class="form-control" value="${announcement.title}" maxlength="128" required>
                </div>
                <div class="form-group">
                    <label>公告内容</label>
                    <textarea name="content" class="form-control" required>${announcement.content}</textarea>
                </div>
                <div class="form-group">
                    <label>发送对象</label>
                    <div class="target-box">
                        <label><input type="checkbox" name="targets" value="ALL" class="target-check target-all"
                                      ${empty announcement.targetRoles || announcement.targetRoles == 'ALL' ? 'checked' : ''}> 所有人</label>
                        <label><input type="checkbox" name="targets" value="TEACHER" class="target-check target-role"
                                      ${announcement.targetRoles != 'ALL' && fn:contains(announcement.targetRoles, 'TEACHER') ? 'checked' : ''}> 老师</label>
                        <label><input type="checkbox" name="targets" value="STUDENT" class="target-check target-role"
                                      ${announcement.targetRoles != 'ALL' && fn:contains(announcement.targetRoles, 'STUDENT') ? 'checked' : ''}> 学生</label>
                        <label><input type="checkbox" name="targets" value="ADMIN" class="target-check target-role"
                                      ${announcement.targetRoles != 'ALL' && fn:contains(announcement.targetRoles, 'ADMIN') ? 'checked' : ''}> 管理员</label>
                    </div>
                </div>
                <div class="form-actions">
                    <button type="submit" name="action" value="draft" class="btn btn-default">存为草稿</button>
                    <button type="submit" name="action" value="publish" class="btn btn-primary">发布公告</button>
                    <a href="admin_announcements.html" class="btn btn-link">返回</a>
                </div>
            </form>
    </div>
</div>
<script>
    $(function () {
        $('.target-all').on('change', function () {
            if (this.checked) {
                $('.target-role').prop('checked', false);
            }
        });
        $('.target-role').on('change', function () {
            if (this.checked) {
                $('.target-all').prop('checked', false);
            }
            if ($('.target-role:checked').length === 0) {
                $('.target-all').prop('checked', true);
            }
        });
    });
</script>
</body>
</html>
