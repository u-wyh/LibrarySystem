<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 作用：读者端图书荐购页面，支持提交、查看荐购记录和撤回待审核的荐购。 --%>
<html>
<head>
    <title>图书荐购</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/bootstrap.min.css">
    <script src="${pageContext.request.contextPath}/static/js/jquery-3.2.1.js"></script>
    <script src="${pageContext.request.contextPath}/static/js/bootstrap.min.js"></script>
    <script>$(function () { $('#header').load('${pageContext.request.contextPath}/reader_header.html'); });</script>
    <style>
        body {
            background: linear-gradient(135deg, #e8ecf4 0%, #d5dce8 100%);
            font-family: -apple-system, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
            margin:0; padding-top:70px;
        }
        .page-wrap { max-width:960px; margin:24px auto 40px; padding:0 16px; }
        .page-title { font-size:22px; font-weight:700; color:#2c3e50; margin-bottom:20px; display:flex; align-items:center; gap:8px; }

        .alert {
            padding:10px 14px; border-radius:8px; font-size:13px; margin-bottom:16px;
        }
        .alert-succ { background:#f6ffed; color:#389e0d; border:1px solid #b7eb8f; }
        .alert-err { background:#fff2f0; color:#cf1322; border:1px solid #ffccc7; }

        .card {
            background:#fff; border-radius:14px; padding:24px 28px 28px; margin-bottom:20px;
            box-shadow:0 2px 16px rgba(0,0,0,0.06); animation:fadeUp .4s ease;
        }
        .card h4 { margin:0 0 18px; font-size:16px; color:#2c3e50; display:flex; align-items:center; gap:6px; }

        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
        .form-grid .full { grid-column:1 / -1; }
        .fgroup label { display:block; font-size:13px; color:#555; margin-bottom:5px; font-weight:500; }
        .fgroup .req { color:#e74c3c; }
        .fgroup input, .fgroup textarea {
            width:100%; padding:10px 12px; border:1px solid #e0e2e8; border-radius:8px;
            font-size:13px; outline:none; transition:0.2s; box-sizing:border-box; background:#f8f9fc;
        }
        .fgroup input:focus, .fgroup textarea:focus { border-color:#5563DE; background:#fff; box-shadow:0 0 0 3px rgba(85,99,222,0.08); }
        .fgroup textarea { min-height:72px; resize:vertical; }

        .btn-wrap { margin-top:6px; text-align:center; }
        .btn-primary {
            padding:10px 48px; background:#5563DE; color:#fff; border:none;
            border-radius:10px; font-size:14px; font-weight:600; cursor:pointer; transition:0.2s;
        }
        .btn-primary:hover { background:#4452c9; transform:translateY(-1px); }

        .empty { padding:50px 20px; text-align:center; color:#8c8f9c; font-size:14px; }
        .table-wrap { overflow-x:auto; }
        table { width:100%; border-collapse:collapse; font-size:13px; }
        th {
            background:#f7f9fc; color:#52667a; padding:12px 10px; text-align:left;
            white-space:nowrap; font-weight:600; border-bottom:1px solid #eef0f4; font-size:12px;
        }
        td { padding:11px 10px; border-bottom:1px solid #f5f6fa; vertical-align:middle; }
        tr:hover td { background:#f8f9fc; }
        .book-name { font-weight:600; color:#2c3e50; }
        .badge {
            display:inline-block; padding:3px 10px; border-radius:10px; font-size:12px; font-weight:500;
        }
        .badge-pending { background:#fff7e6; color:#d48806; }
        .badge-passed { background:#f6ffed; color:#389e0d; }
        .badge-rejected { background:#f5f5f5; color:#8c8f9c; }
        .btn-sm {
            padding:4px 12px; border:none; border-radius:6px; font-size:12px; cursor:pointer; transition:0.15s;
        }
        .btn-withdraw { background:#fff2f0; color:#cf1322; }
        .btn-withdraw:hover { background:#ffccc7; }

        @keyframes fadeUp { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }

        @media (max-width:600px) { .form-grid { grid-template-columns:1fr; } }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="page-title">📋 图书荐购</div>

    <c:if test="${not empty succ}"><div class="alert alert-succ">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-err">${error}</div></c:if>

    <!-- 表单 -->
    <div class="card">
        <h4>📝 提交荐购</h4>
        <form method="post" action="${pageContext.request.contextPath}/reader_purchase_do.html">
            <div class="form-grid">
                <div class="fgroup">
                    <label>书名 <span class="req">*</span></label>
                    <input name="bookName" maxlength="100" required placeholder="例如：深入理解计算机系统">
                </div>
                <div class="fgroup">
                    <label>作者</label>
                    <input name="author" maxlength="100" placeholder="例如：Randal E. Bryant">
                </div>
                <div class="fgroup">
                    <label>出版社</label>
                    <input name="publisher" maxlength="100" placeholder="例如：机械工业出版社">
                </div>
                <div class="fgroup">
                    <label>ISBN</label>
                    <input name="isbn" maxlength="32" placeholder="978711xxxxxx">
                </div>
                <div class="fgroup full">
                    <label>推荐理由</label>
                    <textarea name="reason" maxlength="1000" placeholder="例如：课程学习需要、馆藏缺少、希望补充新版教材等"></textarea>
                </div>
            </div>
            <div class="btn-wrap">
                <button class="btn-primary" type="submit">提交荐购</button>
            </div>
        </form>
    </div>

    <!-- 我的荐购记录 -->
    <div class="card">
        <h4>📄 我的荐购记录</h4>
        <c:choose>
            <c:when test="${empty suggestions}">
                <div class="empty">还没有提交过荐购</div>
            </c:when>
            <c:otherwise>
                <div class="table-wrap">
                    <table>
                        <thead>
                        <tr>
                            <th>书名</th>
                            <th>作者</th>
                            <th>出版社</th>
                            <th>ISBN</th>
                            <th>提交时间</th>
                            <th>状态</th>
                            <th>操作</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${suggestions}" var="s">
                            <tr>
                                <td class="book-name"><c:out value="${s.bookName}"/></td>
                                <td><c:out value="${empty s.author ? '-' : s.author}"/></td>
                                <td><c:out value="${empty s.publisher ? '-' : s.publisher}"/></td>
                                <td><c:out value="${empty s.isbn ? '-' : s.isbn}"/></td>
                                <td style="white-space:nowrap;"><fmt:formatDate value="${s.createDate}" pattern="MM-dd HH:mm"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${s.status == '待审核'}"><span class="badge badge-pending">待审核</span></c:when>
                                        <c:when test="${s.status == '已通过'}"><span class="badge badge-passed">已通过</span></c:when>
                                        <c:otherwise><span class="badge badge-rejected">已驳回</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:if test="${s.status == '待审核'}">
                                        <button class="btn-sm btn-withdraw" onclick="withdraw(${s.suggId}, this)">撤回</button>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<script>
function withdraw(suggId, btn) {
    if (!confirm('确定要撤回这条荐购吗？')) return;
    btn.disabled = true; btn.textContent = '撤回中…';
    $.ajax({
        url: '${pageContext.request.contextPath}/reader_purchase_withdraw.html',
        type: 'POST', data: { suggId: suggId }, dataType: 'json', timeout: 10000,
        success: function(res) {
            if (res.success) {
                var row = $(btn).closest('tr');
                row.find('td').eq(5).html('<span class="badge badge-rejected">已撤回</span>');
                $(btn).replaceWith('<span style="color:#999;font-size:12px;">已撤回</span>');
            } else {
                alert(res.error || '撤回失败');
                btn.disabled = false; btn.textContent = '撤回';
            }
        },
        error: function() {
            alert('网络请求失败');
            btn.disabled = false; btn.textContent = '撤回';
        }
    });
}
</script>
</body>
</html>
