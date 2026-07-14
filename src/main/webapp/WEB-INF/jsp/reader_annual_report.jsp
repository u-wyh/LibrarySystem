<%-- 作用：读者年度阅读报告（雷达图 + 月度趋势 + 推荐图书）。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>年度阅读报告 - ${year}</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>
    <script>$(function(){ $('#header').load('reader_header.html'); });</script>
    <style>
        body {
            background: linear-gradient(135deg, #e8ecf4 0%, #d5dce8 100%);
            font-family: -apple-system, 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', sans-serif;
            padding-top:70px; margin:0;
        }
        .page-wrap { max-width:960px; margin:20px auto 40px; padding:0 16px; }

        .page-title {
            color:#2c3e50; font-size:24px; font-weight:700; margin-bottom:20px;
            display:flex; align-items:center; gap:10px;
        }
        .page-title small { font-size:14px; font-weight:400; color:#8c8f9c; }

        .stat-row { display:flex; gap:16px; margin-bottom:20px; }
        .stat-card {
            flex:1; background:#fff; border-radius:14px; padding:20px; text-align:center;
            box-shadow:0 2px 12px rgba(0,0,0,0.06); animation:fadeUp .4s ease;
        }
        .stat-card .num { font-size:36px; font-weight:700; color:#5563DE; line-height:1.1; }
        .stat-card .lbl { font-size:13px; color:#8c8f9c; margin-top:4px; }

        .chart-card {
            background:#fff; border-radius:14px; padding:24px; margin-bottom:20px;
            box-shadow:0 2px 12px rgba(0,0,0,0.06); animation:fadeUp .5s ease;
        }
        .chart-card h4 { margin:0 0 14px; font-size:16px; color:#2c3e50; display:flex; align-items:center; gap:6px; }
        .chart-box { width:100%; height:320px; }

        .year-bar {
            background:#fff; border-radius:14px; padding:20px 24px;
            box-shadow:0 2px 12px rgba(0,0,0,0.06); animation:fadeUp .6s ease;
        }
        .year-bar h4 { margin:0 0 14px; font-size:16px; color:#2c3e50; }
        .year-bar .ybtn {
            display:inline-block; padding:8px 18px; margin:3px; border-radius:20px;
            font-size:13px; text-decoration:none; transition:0.15s;
            background:#f0f2f5; color:#555;
        }
        .year-bar .ybtn:hover { background:#dde0e8; color:#5563DE; }
        .year-bar .ybtn.active { background:#5563DE; color:#fff; }

        @keyframes fadeUp { from{opacity:0;transform:translateY(16px)} to{opacity:1;transform:translateY(0)} }

        .row-2col { display:flex; gap:16px; margin-bottom:20px; }
        .col-chart { flex:1; min-width:0; }

        @media (max-width:700px) {
            .stat-row { flex-wrap:wrap; }
            .row-2col { flex-wrap:wrap; }
        }
    </style>
</head>
<body>
<div id="header"></div>
<div class="page-wrap">
    <div class="page-title">
        📅 ${year} 年度阅读报告
        <small>${readercard.name}</small>
    </div>

    <!-- 统计卡片 -->
    <div class="stat-row">
        <div class="stat-card">
            <div class="num">${report.totalBorrowed}</div>
            <div class="lbl">📖 本年借阅</div>
        </div>
        <div class="stat-card">
            <div class="num">${report.totalBorrowed > 0 ? '🏆' : '📚'}</div>
            <div class="lbl">${report.totalBorrowed > 0 ? '继续保持阅读习惯' : '开始你的阅读之旅'}</div>
        </div>
    </div>

    <!-- 雷达 + 月度 -->
    <div class="row-2col">
        <div class="col-chart">
            <div class="chart-card">
                <h4>🧭 阅读画像（7 维雷达）</h4>
                <div id="radar" class="chart-box"></div>
            </div>
        </div>
        <div class="col-chart">
            <div class="chart-card">
                <h4>📈 月度借阅趋势</h4>
                <div id="monthly" class="chart-box"></div>
            </div>
        </div>
    </div>

    <!-- 往年报告 -->
    <div class="year-bar">
        <h4>📚 往年报告</h4>
        <div>
            <c:forEach var="h" items="${history}">
                <a href="reader_annual_report.html?year=${h.year}" class="ybtn">
                    ${h.year} <small>(${h.totalBorrowed} 本)</small>
                </a>
            </c:forEach>
            <a href="reader_annual_report.html?year=${year}" class="ybtn active">${year}（当前）</a>
        </div>
    </div>
</div>

<script>
var radar = ${empty report.radarDataJson ? '[]' : report.radarDataJson};
var monthly = ${empty report.monthlyStatsJson ? '[]' : report.monthlyStatsJson};

// 雷达图
var dims = ['哲社法律','经济管理','文化文学','艺术','历史地理','科学技术','医农综合'];
var indicators = [];
for (var i = 0; i < dims.length; i++) {
    indicators.push({name: dims[i], max: 100});
}
echarts.init(document.getElementById('radar')).setOption({
    tooltip: { trigger:'item' },
    radar: { indicator: indicators, center:['50%','50%'], radius:'62%',
        splitArea: { areaStyle: { color: ['rgba(85,99,222,0.02)','rgba(85,99,222,0.06)'] } }
    },
    series: [{
        type:'radar', data:[{ value: radar, name:'本年阅读画像' }],
        areaStyle:{opacity:0.3, color:'rgba(85,99,222,0.4)'},
        lineStyle:{color:'#5563DE', width:2},
        itemStyle:{color:'#5563DE'}
    }]
});

// 月度趋势图
echarts.init(document.getElementById('monthly')).setOption({
    tooltip: { trigger:'axis' },
    grid: { left:'6%', right:'4%', bottom:'8%', top:'6%' },
    xAxis: { type:'category', data: ['1月','2月','3月','4月','5月','6月','7月','8月','9月','10月','11月','12月'],
        axisLine:{lineStyle:{color:'#e0e2e8'}} },
    yAxis: { type:'value', splitLine:{lineStyle:{color:'#f0f2f5', type:'dashed'}} },
    series: [{
        type:'line', data: monthly, smooth: true,
        areaStyle: { opacity: 0.25, color: 'rgba(85,99,222,0.3)' },
        lineStyle: { color: '#5563DE', width: 2 },
        itemStyle: { color: '#5563DE' },
        markLine: {
            silent: true,
            data: monthly.length > 0 ? [{ type:'average', name:'月均' }] : [],
            lineStyle:{color:'#ff7a45', type:'dashed'}
        }
    }]
});
</script>
</body>
</html>
