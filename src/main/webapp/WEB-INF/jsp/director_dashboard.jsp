<%-- 作用：馆长端全馆资产大盘（3 个 ECharts 图表 + 顶部卡片）。 --%>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>馆长端 - 全馆资产大盘</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>
    <style>
        body { background:#f5f7fa; padding-top:70px; }
        .kpi-card { background:white; border-radius:10px; padding:18px;
            box-shadow:0 2px 10px rgba(0,0,0,0.06); text-align:center; }
        .kpi-num { font-size:30px; font-weight:bold; color:#2c3e50; }
        .kpi-label { color:#999; font-size:13px; }
        .chart-box { background:white; border-radius:10px; padding:16px;
            box-shadow:0 2px 10px rgba(0,0,0,0.06); margin-bottom:16px; }
        .chart { width:100%; height:340px; }
    </style>
</head>
<body>
<%@ include file="admin_header.jsp" %>
<div class="container" style="margin-top:30px;">
    <h2>📊 全馆资产大盘</h2>

    <div class="row" style="margin-bottom:20px;">
        <div class="col-md-2"><div class="kpi-card"><div class="kpi-num">${summary.totalBooks}</div><div class="kpi-label">总藏书量</div></div></div>
        <div class="col-md-2"><div class="kpi-card"><div class="kpi-num">${summary.totalReaders}</div><div class="kpi-label">读者总数</div></div></div>
        <div class="col-md-2"><div class="kpi-card"><div class="kpi-num">${summary.monthlyLend}</div><div class="kpi-label">本月借阅</div></div></div>
        <div class="col-md-2"><div class="kpi-card"><div class="kpi-num">${summary.monthlyOverdueRate}%</div><div class="kpi-label">本月逾期率</div></div></div>
        <div class="col-md-2"><div class="kpi-card"><div class="kpi-num">${summary.monthlyAddBook}</div><div class="kpi-label">本月新增</div></div></div>
    </div>

    <div class="row">
        <div class="col-md-6">
            <div class="chart-box">
                <h4>年度采购分类占比</h4>
                <div id="chartPurchase" class="chart"></div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="chart-box">
                <h4>近 12 月借阅趋势</h4>
                <div id="chartTrend" class="chart"></div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="chart-box">
                <h4>热门分类 Top10</h4>
                <div id="chartHot" class="chart"></div>
            </div>
        </div>
        <div class="col-md-6">
            <div class="chart-box">
                <h4>读者类型活跃度</h4>
                <div id="chartActive" class="chart"></div>
            </div>
        </div>
    </div>
</div>

<script>
    var purchase = ${empty purchaseJson ? '[]' : purchaseJson};
    var trend = ${empty trendJson ? '[]' : trendJson};
    var hot = ${empty hotCategoryJson ? '[]' : hotCategoryJson};
    var active = ${empty readerActiveJson ? '[]' : readerActiveJson};

    echarts.init(document.getElementById('chartPurchase')).setOption({
        tooltip: { trigger: 'item' },
        series: [{ type: 'pie', radius: ['40%', '70%'], data: purchase,
            label: { formatter: '{b}: {c} ({d}%)' } }]
    });

    echarts.init(document.getElementById('chartTrend')).setOption({
        tooltip: { trigger: 'axis' },
        xAxis: { type: 'category', data: trend.map(function(x){ return x.month; }) },
        yAxis: { type: 'value' },
        series: [{ type: 'line', data: trend.map(function(x){ return x.cnt; }),
            smooth: true, areaStyle: { opacity: 0.3 }, lineStyle: { color: '#5563DE' } }]
    });

    echarts.init(document.getElementById('chartHot')).setOption({
        tooltip: { trigger: 'axis' },
        xAxis: { type: 'category', data: hot.map(function(x){ return x.name; }),
            axisLabel: { rotate: 30, interval: 0 } },
        yAxis: { type: 'value' },
        series: [{ type: 'bar', data: hot.map(function(x){ return x.cnt; }),
            itemStyle: { color: '#25c6fc' } }]
    });

    echarts.init(document.getElementById('chartActive')).setOption({
        tooltip: { trigger: 'item' },
        series: [{ type: 'pie', radius: '60%', data: active,
            label: { formatter: '{b}: {c}' } }]
    });
</script>
</body>
</html>
