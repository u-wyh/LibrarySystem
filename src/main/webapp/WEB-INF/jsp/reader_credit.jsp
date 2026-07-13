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
            padding: 25px 15px;
            background: linear-gradient(135deg, #f5f7fa 0%, #e4e8ec 100%);
            border-radius: 12px;
            transition: all 0.3s ease;
            border: 1px solid rgba(0,0,0,0.05);
        }
        .stat-item:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.1);
        }
        .stat-icon {
            font-size: 32px;
            margin-bottom: 10px;
            color: #25c6fc;
        }
        .stat-value {
            font-size: 32px;
            font-weight: bold;
            color: #333;
            margin-bottom: 5px;
        }
        .stat-label {
            color: #666;
            font-size: 14px;
        }
        .progress-section {
            margin-top: 30px;
            padding: 20px;
            background: #f9f9f9;
            border-radius: 10px;
        }
        .progress {
            height: 20px;
            border-radius: 10px;
            background: #e0e0e0;
            margin-bottom: 10px;
        }
        .progress-bar {
            border-radius: 10px;
            line-height: 20px;
            font-size: 12px;
        }
        .privilege-item {
            padding: 20px;
            background: white;
            border-radius: 10px;
            border: 1px solid #FFE082;
            margin-bottom: 10px;
            text-align: center;
            transition: all 0.3s ease;
        }
        .privilege-item:hover {
            transform: translateY(-3px);
            box-shadow: 0 5px 15px rgba(255, 152, 0, 0.2);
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
                                    您的借阅权限已被冻结，信用分低于${minCreditScore}分。请先缴纳罚款或归还逾期图书。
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
                        <div class="col-md-3 col-sm-6">
                            <div class="stat-item">
                                <div class="stat-icon"><span class="glyphicon glyphicon-book"></span></div>
                                <div class="stat-value">${credit.totalBorrowed}</div>
                                <div class="stat-label">总借阅次数</div>
                            </div>
                        </div>
                        <div class="col-md-3 col-sm-6">
                            <div class="stat-item">
                                <div class="stat-icon"><span class="glyphicon glyphicon-ok-circle"></span></div>
                                <div class="stat-value">${credit.totalReturned}</div>
                                <div class="stat-label">已归还次数</div>
                            </div>
                        </div>
                        <div class="col-md-3 col-sm-6">
                            <div class="stat-item">
                                <div class="stat-icon"><span class="glyphicon glyphicon-yen"></span></div>
                                <div class="stat-value">¥${credit.totalFined}</div>
                                <div class="stat-label">累计罚金</div>
                            </div>
                        </div>
                        <div class="col-md-3 col-sm-6">
                            <div class="stat-item">
                                <div class="stat-icon"><span class="glyphicon glyphicon-signal"></span></div>
                                <div class="stat-value">${borrowLimit}本</div>
                                <div class="stat-label">当前借阅上限</div>
                            </div>
                        </div>
                    </div>

                    <!-- 信用分进度条 -->
                    <div class="progress-section">
                        <h4 style="margin-bottom: 15px;"><span class="glyphicon glyphicon-road"></span> 信用成长之路</h4>
                        <div class="progress">
                            <div class="progress-bar progress-bar-success" role="progressbar"
                                 style="width: ${credit.creditScore}%; min-width: 2em;"
                                 aria-valuenow="${credit.creditScore}" aria-valuemin="0" aria-valuemax="120">
                                ${credit.creditScore}分
                            </div>
                        </div>
                        <div class="row text-center" style="margin-top: 15px;">
                            <div class="col-xs-4">
                                <span class="label label-danger">冻结 (&lt;${minCreditScore})</span>
                                <p class="text-muted" style="font-size: 12px; margin-top: 5px;">暂停借阅</p>
                            </div>
                            <div class="col-xs-4">
                                <span class="label label-success">正常 (60-89)</span>
                                <p class="text-muted" style="font-size: 12px; margin-top: 5px;">基础权益</p>
                            </div>
                            <div class="col-xs-4">
                                <span class="label label-warning">特权 (≥90)</span>
                                <p class="text-muted" style="font-size: 12px; margin-top: 5px;">加倍权益</p>
                            </div>
                        </div>
                    </div>
                </div>

                <c:if test="${isPrivileged}">
                    <div class="credit-card" style="background: linear-gradient(135deg, #FFF9E6 0%, #FFF3CD 100%); border: 1px solid #FFE082;">
                        <h3><span class="glyphicon glyphicon-star" style="color: #FF9800;"></span> 特权权益 <span class="badge" style="background: #FF9800;">VIP</span></h3>
                        <hr>
                        <div class="row">
                            <div class="col-md-4">
                                <div class="privilege-item">
                                    <div class="text-center" style="margin-bottom: 10px;">
                                        <span class="glyphicon glyphicon-book" style="font-size: 36px; color: #FF9800;"></span>
                                    </div>
                                    <strong>借阅数量加倍</strong>
                                    <p class="text-muted" style="font-size: 13px; margin-top: 5px;">当前规则可借 ${borrowLimit} 本图书</p>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="privilege-item">
                                    <div class="text-center" style="margin-bottom: 10px;">
                                        <span class="glyphicon glyphicon-time" style="font-size: 36px; color: #FF9800;"></span>
                                    </div>
                                    <strong>借阅期限延长</strong>
                                    <p class="text-muted" style="font-size: 13px; margin-top: 5px;">当前借阅期限 ${borrowDays} 天</p>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="privilege-item">
                                    <div class="text-center" style="margin-bottom: 10px;">
                                        <span class="glyphicon glyphicon-fire" style="font-size: 36px; color: #FF9800;"></span>
                                    </div>
                                    <strong>优先预约</strong>
                                    <p class="text-muted" style="font-size: 13px; margin-top: 5px;">热门图书预约优先权<br><small>抢先借阅热门图书</small></p>
                                </div>
                            </div>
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
                                <td>按时还书（≤${borrowDays}天）</td>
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
                            <li><strong>冻结（低于${minCreditScore}分）</strong>：暂停借阅和预约权限，需处理逾期罚款</li>
                            <li><strong>当前规则</strong>：最多可借/预约 ${borrowLimit} 本，借阅期限 ${borrowDays} 天，逾期罚金 ${finePerDay} 元/天</li>
                            <li><strong>信用维护</strong>：按时还书可提升信用分，逾期还书会扣减信用分</li>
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
