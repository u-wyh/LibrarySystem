<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的信用分 - 图书管理系统</title>
    <link href="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background: #f5f7fa;
            padding-top: 60px;
        }
        .credit-card {
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 20px rgba(0,0,0,0.1);
            padding: 30px;
            margin-bottom: 20px;
        }
        .credit-score {
            text-align: center;
            padding: 30px;
        }
        .score-value {
            font-size: 72px;
            font-weight: bold;
            color: #4CAF50;
        }
        .score-value.frozen {
            color: #f44336;
        }
        .score-value.privileged {
            color: #FF9800;
        }
        .credit-level {
            font-size: 24px;
            margin-top: 10px;
            padding: 5px 15px;
            border-radius: 20px;
            display: inline-block;
        }
        .level-normal {
            background: #4CAF50;
            color: white;
        }
        .level-frozen {
            background: #f44336;
            color: white;
        }
        .level-privileged {
            background: #FF9800;
            color: white;
        }
        .stat-item {
            text-align: center;
            padding: 15px;
            background: #f9f9f9;
            border-radius: 8px;
        }
        .stat-value {
            font-size: 28px;
            font-weight: bold;
            color: #333;
        }
        .stat-label {
            color: #666;
            margin-top: 5px;
        }
        .privilege-item {
            padding: 15px;
            background: #FFF9E6;
            border-left: 4px solid #FF9800;
            margin-bottom: 10px;
        }
    </style>
</head>
<body>
    <%@ include file="reader_header.jsp" %>

    <div class="container">
        <div class="row">
            <div class="col-md-12">
                <div class="credit-card">
                    <h2>我的信用分</h2>
                    <hr>
                    <div class="credit-score">
                        <div class="score-value ${credit.creditLevel == '冻结' ? 'frozen' : (credit.creditScore >= 90 ? 'privileged' : '')}">
                            ${credit.creditScore}
                        </div>
                        <div class="credit-level level-${credit.creditLevel}">
                            ${credit.creditLevel == '正常' ? '正常用户' : (credit.creditLevel == '冻结' ? '权限冻结' : '特权用户')}
                        </div>
                        <p style="color: #666; margin-top: 20px;">
                            <c:choose>
                                <c:when test="${credit.creditLevel == '冻结'}">
                                    您的借阅权限已被冻结，信用分低于60分。请先缴纳罚款或归还逾期图书。
                                </c:when>
                                <c:when test="${credit.creditScore >= 90}">
                                    恭喜您成为特权用户，享受借阅数量和借阅期限的双重优惠！
                                </c:when>
                                <c:otherwise>
                                    保持良好的借阅习惯，按时还书可提升信用分。
                                </c:otherwise>
                            </c:choose>
                        </p>
                    </div>

                    <div class="row" style="margin-top: 30px;">
                        <div class="col-md-3">
                            <div class="stat-item">
                                <div class="stat-value">${credit.totalBorrowed}</div>
                                <div class="stat-label">总借阅次数</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-item">
                                <div class="stat-value">${credit.totalReturned}</div>
                                <div class="stat-label">已归还次数</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-item">
                                <div class="stat-value">¥${credit.totalFined}</div>
                                <div class="stat-label">累计罚金</div>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="stat-item">
                                <div class="stat-value">${borrowLimit}本</div>
                                <div class="stat-label">当前借阅上限</div>
                            </div>
                        </div>
                    </div>
                </div>

                <c:if test="${isPrivileged}">
                    <div class="credit-card">
                        <h3><span class="glyphicon glyphicon-star" style="color: #FF9800;"></span> 特权权益</h3>
                        <hr>
                        <div class="privilege-item">
                            <strong>借阅数量加倍</strong> - 可同时借阅10本图书（普通用户5本）
                        </div>
                        <div class="privilege-item">
                            <strong>借阅期限延长</strong> - 借阅期限延长至60天（普通用户30天）
                        </div>
                        <div class="privilege-item">
                            <strong>优先预约</strong> - 热门图书预约时享有优先权
                        </div>
                    </div>
                </c:if>

                <div class="credit-card">
                    <h3>信用分规则</h3>
                    <hr>
                    <table class="table table-striped">
                        <thead>
                            <tr>
                                <th>行为</th>
                                <th>分值变化</th>
                                <th>说明</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td>初始分值</td>
                                <td><span class="label label-success">+100</span></td>
                                <td>新注册读者默认100分</td>
                            </tr>
                            <tr>
                                <td>按时还书（≤30天）</td>
                                <td><span class="label label-success">+2</span></td>
                                <td>每次按时还书加2分，上限120分</td>
                            </tr>
                            <tr>
                                <td>逾期≤7天</td>
                                <td><span class="label label-danger">-5</span></td>
                                <td>每超期1次扣5分</td>
                            </tr>
                            <tr>
                                <td>逾期8-30天</td>
                                <td><span class="label label-danger">-10</span></td>
                                <td>每超期1次扣10分</td>
                            </tr>
                            <tr>
                                <td>逾期>30天</td>
                                <td><span class="label label-danger">-20</span></td>
                                <td>每超期1次扣20分</td>
                            </tr>
                            <tr>
                                <td>遗失图书</td>
                                <td><span class="label label-danger">-50</span></td>
                                <td>图书遗失需赔偿并扣分</td>
                            </tr>
                        </tbody>
                    </table>

                    <div style="margin-top: 20px;">
                        <h4>信用等级</h4>
                        <ul>
                            <li><strong>冻结（<60分）</strong>：暂停借阅权限，需处理逾期罚款</li>
                            <li><strong>正常（60-89分）</strong>：正常借阅，上限5本，期限30天</li>
                            <li><strong>特权（≥90分）</strong>：享受加倍权益，上限10本，期限60天</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.bootcdn.net/ajax/libs/jquery/3.3.1/jquery.min.js"></script>
    <script src="https://cdn.bootcdn.net/ajax/libs/bootstrap/3.3.7/js/bootstrap.min.js"></script>
</body>
</html>