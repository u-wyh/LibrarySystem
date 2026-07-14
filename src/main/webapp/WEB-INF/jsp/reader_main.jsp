<%-- 作用：读者首页，集中展示借阅入口、个人常用功能与阅读画像速览。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>${readercard.name}的主页</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>
    <script>
        $(function () {
            $('#header').load('reader_header.html');
        });
    </script>
    <style>
        body {
            background: linear-gradient(135deg, #74ABE2 0%, #5563DE 100%);
            background-attachment: fixed;
            margin: 0;
            padding-top: 80px;
        }
        .glass-card {
            position: fixed; top: 50%; left: 50%;
            transform: translate(-50%, -50%);
            width: 720px; padding: 36px 50px;
            background: rgba(255,255,255,0.18);
            backdrop-filter: blur(12px);
            border: 1px solid rgba(255,255,255,0.4);
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.1);
            text-align: center;
        }
        .glass-card-title { color:#fff; font-size:36px; font-weight:600; margin-bottom:8px; }
        .glass-card-subtitle { color: rgba(255,255,255,0.9); font-size:20px; margin-bottom:24px; }
        .glass-card-desc { color: rgba(255,255,255,0.85); font-size:15px; line-height:1.7; }
        .quick-grid {
            display:grid; grid-template-columns:repeat(4,1fr); gap:12px; margin-top:24px;
        }
        .quick-grid a {
            color:#fff; text-decoration:none;
            background: rgba(255,255,255,0.18);
            padding:14px 6px; border-radius:10px;
            font-size:14px; transition:0.2s;
        }
        .quick-grid a:hover { background: rgba(255,255,255,0.35); }
        .feature-row {
            position: fixed; right: 24px; top: 100px;
            width: 280px;
            background: rgba(255,255,255,0.85);
            border-radius: 12px; padding: 16px;
            box-shadow: 0 4px 16px rgba(0,0,0,0.15);
        }
        .feature-row h4 { margin-top:0; font-size:16px; }
        .feature-row .credit-line { font-size:28px; font-weight:600; color:#2c3e50; }
        .radar-box { width:100%; height:240px; }
        .notice-list { margin-top:18px; border-top:1px solid rgba(0,0,0,0.08); padding-top:14px; }
        .notice-list a { display:block; color:#2c3e50; font-size:13px; line-height:1.7; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .notice-list .empty { color:#999; font-size:13px; margin:0; }
        .recommend-panel {
            position: fixed; left: 24px; top: 100px;
            width: 280px;
            background: rgba(255,255,255,0.88);
            border-radius: 12px; padding: 16px;
            box-shadow: 0 4px 16px rgba(0,0,0,0.15);
        }
        .recommend-panel h4 { margin-top:0; font-size:16px; color:#2c3e50; }
        .recommend-item { display:block; padding:10px 0; border-top:1px solid rgba(0,0,0,0.08); color:#2c3e50; text-decoration:none; }
        .recommend-item:first-of-type { border-top:none; }
        .recommend-item:hover { color:#5563DE; text-decoration:none; }
        .recommend-title { font-size:13px; font-weight:600; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .recommend-meta { margin-top:3px; font-size:12px; color:#7a8494; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .book-tag { display:inline-block; margin-right:4px; padding:1px 6px; border-radius:8px; font-size:11px; font-weight:600; }
        .book-tag-rec { background:#fff1f0; color:#cf1322; }
    </style>
</head>
<body>
<div id="header"></div>

<div class="glass-card">
    <div class="glass-card-title">上海大学图书管理系统</div>
    <div class="glass-card-subtitle">智能 · 高效 · 便携</div>
    <div class="glass-card-desc">本系统提供全面的图书管理功能，包括图书查询、借阅管理、信用分、预约、荐购、年度报告等。</div>
    <div class="quick-grid">
        <a href="reader_books.html">图书检索</a>
       
        <a href="myLendHistory.html">借阅历史</a>
        <a href="reservation/list.html">我的预约</a>
        <a href="reader_messages.html">消息盒子</a>
        <a href="reader_announcements.html">公告通知</a>
        <a href="reader_credit.html">我的信用</a>
        <a href="reader_overdue_detail.html">超期明细</a>
        <a href="reader_annual_report.html">年度报告</a>
    </div>
</div>

<div class="recommend-panel">
    <h4>书籍推荐 <span id="recHint" style="font-size:11px;color:#999;font-weight:normal;"></span></h4>
    <div id="recList">
        <c:forEach var="b" items="${recommendedBooks}">
            <a class="recommend-item" href="reader_book_detail.html?bookId=${b.bookId}">
                <div class="recommend-title">${b.name}</div>
                <div class="recommend-meta">
                    <c:if test="${b.recommendFlag == 1}"><span class="book-tag book-tag-rec">推荐</span></c:if>
                    ${b.author}
                </div>
            </a>
        </c:forEach>
        <c:if test="${empty recommendedBooks}"><p style="color:#999;font-size:13px;margin:0;">暂无书籍推荐</p></c:if>
    </div>
</div>

<script>
$(function() {
    $.ajax({
        url: '/ai/recommend',
        type: 'GET',
        dataType: 'json',
        timeout: 15000,
        success: function(res) {
            if (res.success && res.books && res.books.length > 0) {
                var html = '';
                for (var i = 0; i < res.books.length; i++) {
                    var b = res.books[i];
                    var reason = b.reason || '';
                    var tagHtml = reason ? '<span class="book-tag book-tag-rec" style="font-size:10px;">' + esc(reason.substring(0,8)) + '</span> ' : '';
                    html += '<a class="recommend-item" href="reader_book_detail.html?bookId=' + b.bookId + '">';
                    html += '<div class="recommend-title">' + tagHtml + esc(b.name) + '</div>';
                    html += '<div class="recommend-meta">' + esc(b.author || '') + '</div>';
                    html += '</a>';
                }
                $('#recList').html(html);
                $('#recHint').text('· 基于你的阅读记录');
            }
        }
    });
});
function esc(s) { if (!s) return ''; return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
</script>

<div class="feature-row">
    <h4>📊 阅读画像速览</h4>
    <c:choose>
        <c:when test="${not empty summary}">
            <div class="credit-line">${summary.totalBorrowed} <span style="font-size:14px;">本/年</span></div>
            <div id="miniRadar" class="radar-box"></div>
            <script>
                var chart = echarts.init(document.getElementById('miniRadar'));
                var radar = ${empty summary.radarDataJson ? '[]' : summary.radarDataJson};
                chart.setOption({
                    radar: { indicator: [
                        {name:'文学', max:100}, {name:'科技', max:100},
                        {name:'社科', max:100}, {name:'艺术', max:100}, {name:'综合', max:100}
                    ]},
                    series: [{ type:'radar', data:[{ value: radar, name:'阅读画像' }],
                        areaStyle:{opacity:0.4}, lineStyle:{color:'#5563DE'} }]
                });
            </script>
        </c:when>
        <c:otherwise>
            <p style="color:#999;font-size:13px;">暂无年度报告，<a href="reader_annual_report.html">立即生成</a></p>
        </c:otherwise>
    </c:choose>
    <h4 style="margin-top:18px;">📚 图书推荐</h4>
    <ul style="padding-left:18px;font-size:13px;margin-bottom:0;">
        <c:forEach var="b" items="${recommends}" varStatus="vs">
            <c:if test="${vs.index < 4}">
                <li>${b.name} <span style="color:#999;">· ${b.class_name}</span></li>
            </c:if>
        </c:forEach>
        <c:if test="${empty recommends}"><li style="color:#999;">更多借阅后将出现推荐</li></c:if>
    </ul>
    <div class="notice-list">
        <h4 style="margin-top:0;">公告通知</h4>
        <c:forEach var="a" items="${announcements}">
            <a href="reader_announcement_detail.html?annId=${a.annId}">${a.title}</a>
        </c:forEach>
        <c:if test="${empty announcements}"><p class="empty">暂无公告</p></c:if>
    </div>
</div>
</body>
</html>
