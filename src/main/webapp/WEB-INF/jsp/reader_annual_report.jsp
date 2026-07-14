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
        body { background: linear-gradient(135deg, #74ABE2 0%, #5563DE 100%);
               background-attachment: fixed; padding-top:100px; }
        .card { background: rgba(255,255,255,0.95); border-radius: 12px;
                padding: 20px; margin-bottom: 16px; box-shadow: 0 4px 16px rgba(0,0,0,0.1); }
        .chart-box { width: 100%; height: 320px; }
        .stat-num { font-size: 32px; font-weight: bold; color: #5563DE; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="container">
    <h2 style="color:white;">📅 ${year} 年度阅读报告</h2>

    <div class="row">
        <div class="col-md-3">
            <div class="card text-center">
                <div class="stat-num">${report.totalBorrowed}</div>
                <div style="color:#666;">本年借阅</div>
            </div>
        </div>
        <div class="col-md-9">
            <div class="card">
                <h4>🧭 阅读画像（5 维雷达）</h4>
                <div id="radar" class="chart-box"></div>
            </div>
        </div>
    </div>

    <div class="row">
        <div class="col-md-12">
            <div class="card">
                <h4>📈 月度借阅趋势</h4>
                <div id="monthly" class="chart-box"></div>
            </div>
        </div>
    </div>

    <div class="card">
        <h4>📅 往年报告</h4>
        <c:forEach var="h" items="${history}">
            <a href="reader_annual_report.html?year=${h.year}" class="btn btn-default" style="margin:3px;">
                ${h.year} <small>(${h.totalBorrowed} 本)</small>
            </a>
        </c:forEach>
        <a href="reader_annual_report.html?year=${year}" class="btn btn-primary" style="margin:3px;">${year}（当前）</a>
    </div>
</div>

<script>
    var radar = ${empty report.radarDataJson ? '[]' : report.radarDataJson};
    var monthly = ${empty report.monthlyStatsJson ? '[]' : report.monthlyStatsJson};

    var dims = ['哲社法律','经济管理','文化文学','艺术','历史地理','科学技术','医农综合'];
    var indicators = [];
    for (var i = 0; i < dims.length; i++) {
        indicators.push({name: dims[i], max: 100});
    }
    echarts.init(document.getElementById('radar')).setOption({
        radar: { indicator: indicators, center:['50%','50%'], radius:'65%' },
        series: [{ type:'radar', data:[{ value: radar, name:'本年阅读画像' }],
            areaStyle:{opacity:0.35}, lineStyle:{color:'#5563DE', width:2},
            itemStyle:{color:'#5563DE'} }]
    });

    echarts.init(document.getElementById('monthly')).setOption({
        xAxis: { type:'category', data: ['1月','2月','3月','4月','5月','6月','7月','8月','9月','10月','11月','12月'] },
        yAxis: { type:'value' },
        series: [{ type:'line', data: monthly, smooth: true, areaStyle: { opacity: 0.3 },
            lineStyle: { color: '#5563DE' }, itemStyle: { color: '#5563DE' } }]
    });
</script>
</body>
</html>
