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
            min-height: 100vh;
        }
        /* 主欢迎卡片 */
        .welcome-card {
            width: 780px;
            margin: 20px auto 24px;
            padding: 32px 44px;
            background: rgba(255,255,255,0.18);
            backdrop-filter: blur(12px);
            border: 1px solid rgba(255,255,255,0.4);
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.1);
            text-align: center;
        }
        .welcome-title { color:#fff; font-size:32px; font-weight:600; margin-bottom:4px; }
        .welcome-sub { color: rgba(255,255,255,0.9); font-size:18px; margin-bottom:6px; }
        .welcome-desc { color: rgba(255,255,255,0.85); font-size:14px; line-height:1.6; }
        .quick-grid {
            display:grid; grid-template-columns:repeat(4,1fr); gap:10px; margin-top:20px;
        }
        .quick-grid a {
            color:#fff; text-decoration:none;
            background: rgba(255,255,255,0.18);
            padding:12px 6px; border-radius:10px;
            font-size:14px; transition:0.2s;
        }
        .quick-grid a:hover { background: rgba(255,255,255,0.35); transform:translateY(-1px); }

        /* 下方内容区 */
        .content-row {
            width: 780px;
            margin: 0 auto 40px;
            display: flex;
            gap: 20px;
        }
        .content-card {
            flex: 1;
            background: rgba(255,255,255,0.88);
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 4px 16px rgba(0,0,0,0.12);
        }
        .content-card h4 {
            margin: 0 0 14px; font-size:15px; color:#2c3e50;
            display:flex; align-items:center; gap:6px;
        }
        .content-card h4 .badge {
            font-size:11px; background:#5563DE; color:#fff;
            padding:1px 8px; border-radius:10px; font-weight:400;
        }
        .stat-number { font-size:32px; font-weight:700; color:#2c3e50; }
        .stat-label { font-size:13px; color:#7a8494; margin-left:4px; }
        .radar-box { width:100%; height:220px; margin-top:4px; }

        /* 推荐列表 */
        .rec-list { list-style:none; padding:0; margin:0; }
        .rec-list li {
            padding:10px 0; border-top:1px solid rgba(0,0,0,0.06);
            display:flex; justify-content:space-between; align-items:center;
        }
        .rec-list li:first-child { border-top:none; padding-top:0; }
        .rec-info { flex:1; min-width:0; }
        .rec-name { font-size:13px; font-weight:600; color:#2c3e50; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .rec-meta { font-size:12px; color:#7a8494; margin-top:2px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .rec-tag {
            flex-shrink:0; margin-left:8px;
            font-size:11px; background:#f0f5ff; color:#5563DE;
            padding:2px 8px; border-radius:8px; white-space:nowrap;
        }
        .rec-empty { color:#999; font-size:13px; text-align:center; padding:20px 0; }
        .rec-link { color:inherit; text-decoration:none; }
        .rec-link:hover { color:#5563DE; }
        .rec-link:hover .rec-name { color:#5563DE; }
    </style>
</head>
<body>
<div id="header"></div>

<div class="welcome-card">
    <div class="welcome-title">上海大学图书管理系统</div>
    <div class="welcome-sub">智能 · 高效 · 便携</div>
    <div class="welcome-desc">${readercard.name}，欢迎回来！这里可以管理你的借阅、预约和阅读数据。</div>
    <div class="quick-grid">
        <a href="reader_books.html">🔍 图书检索</a>
        <a href="myLendHistory.html">📖 借阅历史</a>
        <a href="reservation/list.html">📌 我的预约</a>
        <a href="reader_messages.html">💬 消息盒子</a>
        <a href="reader_credit.html">⭐ 我的信用</a>
        <a href="reader_annual_report.html">📊 年度报告</a>
        <a href="reader_purchase.html">📋 图书荐购</a>
        <a href="favorites.html">❤️ 我的收藏</a>
    </div>
</div>

<div class="content-row">
    <!-- 左侧：阅读画像 -->
    <div class="content-card" style="flex:0 0 340px;">
        <h4>📊 阅读画像速览</h4>
        <c:choose>
            <c:when test="${not empty summary}">
                <div><span class="stat-number">${summary.totalBorrowed}</span><span class="stat-label">本年借阅</span></div>
                <div id="miniRadar" class="radar-box"></div>
                <script>
                    var chart = echarts.init(document.getElementById('miniRadar'));
                    var radar = ${empty summary.radarDataJson ? '[]' : summary.radarDataJson};
                    var dims = ['哲社法律','经济管理','文化文学','艺术','历史地理','科学技术','医农综合'];
                    var indicators = [];
                    for (var i = 0; i < dims.length; i++) {
                        indicators.push({name: dims[i], max: 100});
                    }
                    chart.setOption({
                        radar: { indicator: indicators, center:['50%','50%'], radius:'62%' },
                        series: [{
                            type:'radar', data:[{ value: radar, name:'阅读画像' }],
                            areaStyle:{opacity:0.3}, lineStyle:{color:'#5563DE', width:2},
                            itemStyle:{color:'#5563DE'}
                        }]
                    });
                </script>
            </c:when>
            <c:otherwise>
                <p style="color:#999;font-size:13px;text-align:center;padding:40px 0;">
                    暂无阅读数据<br>
                    <a href="reader_annual_report.html" style="color:#5563DE;">立即生成报告</a>
                </p>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- 右侧：个性化推荐 -->
    <div class="content-card">
        <h4>📚 为你推荐 <span class="badge" id="recHint">基于你的阅读记录</span></h4>
        <div id="recList">
            <c:choose>
                <c:when test="${not empty recommends}">
                    <ul class="rec-list">
                        <c:forEach var="b" items="${recommends}" varStatus="vs">
                            <c:if test="${vs.index < 6}">
                            <li>
                                <a class="rec-link" href="reader_book_detail.html?bookId=${b.book_id}">
                                    <div class="rec-info">
                                        <div class="rec-name">${b.name}</div>
                                        <div class="rec-meta">${b.author} · ${b.class_name}</div>
                                    </div>
                                </a>
                                <span class="rec-tag">推荐</span>
                            </li>
                            </c:if>
                        </c:forEach>
                    </ul>
                </c:when>
                <c:otherwise>
                    <div class="rec-empty">📖 多借阅几本书，推荐会更精准哦</div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script>
$(function() {
    // 加载基于AI的个性化推荐（替换右侧列表）
    $.ajax({
        url: '${pageContext.request.contextPath}/ai/recommend',
        type: 'GET',
        dataType: 'json',
        timeout: 15000,
        success: function(res) {
            if (res.success && res.books && res.books.length > 0) {
                var html = '<ul class="rec-list">';
                for (var i = 0; i < res.books.length; i++) {
                    var b = res.books[i];
                    var reason = b.reason || '';
                    var tag = reason ? reason.replace(/[^一-龥a-zA-Z]/g,'').substring(0,6) : '推荐';
                    html += '<li>';
                    html += '<a class="rec-link" href="reader_book_detail.html?bookId=' + b.bookId + '">';
                    html += '<div class="rec-info">';
                    html += '<div class="rec-name">' + esc(b.name) + '</div>';
                    html += '<div class="rec-meta">' + esc(b.author || '') + '</div>';
                    html += '</div></a>';
                    html += '<span class="rec-tag">' + esc(tag) + '</span>';
                    html += '</li>';
                }
                html += '</ul>';
                $('#recList').html(html);
                $('#recHint').text('AI个性化推荐');
            }
        }
    });
});
function esc(s) { if (!s) return ''; return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
</script>
</body>
</html>
