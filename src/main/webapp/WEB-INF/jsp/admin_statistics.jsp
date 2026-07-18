<%-- 作用：管理员统计大屏与 Redis 高并发缓存控制台。 --%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>统计大屏 - 图书管理系统</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <style>
        body { background:#f5f7fa; padding-top:100px; color:#263238; }
        .page-title { margin-bottom:18px; font-weight:600; }
        .metric-grid { display:grid; grid-template-columns:repeat(4, minmax(0,1fr)); gap:14px; margin-bottom:18px; }
        .metric { background:#fff; border:1px solid #e8eef3; border-radius:8px; padding:16px 18px; min-height:96px; }
        .metric .label { color:#667784; font-size:13px; padding:0; }
        .metric .value { font-size:28px; font-weight:700; margin-top:8px; color:#1b4b72; }
        .panel { border-radius:8px; border:1px solid #e8eef3; box-shadow:none; }
        .panel-heading { background:#fff !important; font-weight:600; }
        .toolbar { display:flex; gap:10px; align-items:center; flex-wrap:wrap; }
        .status-on { color:#168a45; font-weight:700; }
        .status-off { color:#b23b3b; font-weight:700; }
        .muted { color:#78909c; }
        @media (max-width: 992px) { .metric-grid { grid-template-columns:repeat(2, minmax(0,1fr)); } }
        @media (max-width: 560px) { .metric-grid { grid-template-columns:1fr; } }
    </style>
</head>
<body>
<%@ include file="admin_header.jsp" %>
<div class="container">
    <h2 class="page-title">借阅统计大屏</h2>
    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>

    <div class="metric-grid">
        <div class="metric"><div class="label">总借阅量</div><div class="value">${dashboard.overview.totalBorrows}</div></div>
        <div class="metric"><div class="label">当前借出</div><div class="value">${dashboard.overview.activeBorrows}</div></div>
        <div class="metric"><div class="label">逾期率</div><div class="value">${dashboard.overview.overdueRate}%</div></div>
        <div class="metric"><div class="label">参与借阅读者</div><div class="value">${dashboard.overview.borrowReaders}</div></div>
        <div class="metric"><div class="label">馆藏种数</div><div class="value">${dashboard.overview.bookTitles}</div></div>
        <div class="metric"><div class="label">馆藏总册数</div><div class="value">${dashboard.overview.totalStock}</div></div>
        <div class="metric"><div class="label">可借册数</div><div class="value">${dashboard.overview.availableStock}</div></div>
        <div class="metric"><div class="label">未读消息</div><div class="value">${dashboard.overview.unreadMessages}</div></div>
    </div>

    <div class="panel panel-default">
        <div class="panel-heading">Redis 高并发缓存</div>
        <div class="panel-body">
            <div class="toolbar">
                <span>状态：
                    <c:choose>
                        <c:when test="${cacheStatus.enabled}"><span class="status-on">已开启</span></c:when>
                        <c:otherwise><span class="status-off">已关闭</span></c:otherwise>
                    </c:choose>
                </span>
                <span>模式：${cacheStatus.mode}</span>
                <span>命中：${cacheStatus.hits}</span>
                <span>未命中：${cacheStatus.misses}</span>
                <span>本地缓存：${cacheStatus.localSize}</span>
                <form action="admin_cache_toggle.html" method="post" style="display:inline;">
                    <input type="hidden" name="enabled" value="${!cacheStatus.enabled}">
                    <button type="submit" class="btn btn-primary btn-sm">${cacheStatus.enabled ? '关闭缓存' : '开启缓存'}</button>
                </form>
            </div>
            <c:if test="${not empty cacheStatus.lastError}">
                <p class="muted" style="margin-top:10px;">最近 Redis 连接信息：${cacheStatus.lastError}</p>
            </c:if>
            <hr>
            <form class="form-inline" action="admin_cache_benchmark.html" method="post">
                <div class="form-group">
                    <label>模拟用户数</label>
                    <input type="number" min="1" max="200" class="form-control" name="users" value="20">
                </div>
                <div class="form-group" style="margin-left:10px;">
                    <label>每用户请求数</label>
                    <input type="number" min="1" max="200" class="form-control" name="requestsPerUser" value="10">
                </div>
                <button type="submit" class="btn btn-success" style="margin-left:10px;">运行对比实验</button>
            </form>
            <c:if test="${not empty benchmark}">
                <div class="alert alert-info" style="margin-top:14px;">
                    用户 ${benchmark.users} 人，总请求 ${benchmark.totalRequests} 次；
                    未开启缓存 ${benchmark.noCacheMs} ms，开启缓存 ${benchmark.cacheMs} ms，
                    提升 ${benchmark.improvement}。
                </div>
            </c:if>
        </div>
    </div>

    <div class="row">
        <div class="col-md-6">
            <div class="panel panel-default">
                <div class="panel-heading">借阅趋势</div>
                <table class="table table-striped table-hover">
                    <thead><tr><th>日期</th><th>借出</th><th>归还</th></tr></thead>
                    <tbody>
                    <c:forEach var="r" items="${dashboard.trend}">
                        <tr><td>${r.day}</td><td>${r.borrowCount}</td><td>${r.returnCount}</td></tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
        <div class="col-md-6">
            <div class="panel panel-default">
                <div class="panel-heading">热门分类</div>
                <table class="table table-striped table-hover">
                    <thead><tr><th>分类</th><th>借阅量</th></tr></thead>
                    <tbody>
                    <c:forEach var="r" items="${dashboard.popularCategories}">
                        <tr><td>${r.className}</td><td>${r.borrowCount}</td></tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="row">
        <div class="col-md-6">
            <div class="panel panel-default">
                <div class="panel-heading">活跃读者</div>
                <table class="table table-striped table-hover">
                    <thead><tr><th>读者</th><th>证号</th><th>借阅量</th></tr></thead>
                    <tbody>
                    <c:forEach var="r" items="${dashboard.activeReaders}">
                        <tr><td>${r.readerName}</td><td>${r.readerNo}</td><td>${r.borrowCount}</td></tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
        <div class="col-md-6">
            <div class="panel panel-default">
                <div class="panel-heading">馆藏状态</div>
                <table class="table table-striped table-hover">
                    <thead><tr><th>状态</th><th>种数</th><th>总册</th><th>可借</th></tr></thead>
                    <tbody>
                    <c:forEach var="r" items="${dashboard.collectionStatus}">
                        <tr><td>${r.status}</td><td>${r.titleCount}</td><td>${r.totalStock}</td><td>${r.availableStock}</td></tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
</body>
</html>
