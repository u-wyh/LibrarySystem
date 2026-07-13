<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- 作用：读者图书详情页，展示图书介绍与可借状态并支持借阅操作。 --%>
<html>
<head>
    <title>《 ${detail.name}》</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js" ></script>
    <script>
        $(function () {
            $('#header').load('reader_header.html');
        })
    </script>
    <style>
        .detail-wrap { width:70%; max-width:960px; margin:26px auto; }
        .rating-summary { color:#f0ad4e; font-size:18px; font-weight:700; }
        .review-item { padding:15px 0; border-bottom:1px solid #edf0f4; }
        .review-item:last-child { border-bottom:none; }
        .review-meta { color:#8795a5; font-size:13px; margin-bottom:7px; }
        .review-score { color:#f0ad4e; font-weight:700; }
        .detail-actions { display:flex; gap:10px; }
        .detail-actions > * { flex:1; }
    </style>
</head>
<body background="static/img/lizhi.jpg" style=" background-repeat:no-repeat ;
background-size:100% 100%;
background-attachment: fixed;
margin: 0;
padding-top: 80px;">
<div id="header"></div>
<div class="detail-wrap">
    <div class="panel panel-primary">
        <div class="panel-heading">
            <h3 class="panel-title">《 ${detail.name}》</h3>
        </div>
        <div class="panel-body">
            <table class="table table-hover">
                <tbody>
                <tr>
                    <th width="15%">书名</th>
                    <td>${detail.name}</td>
                </tr>
                <tr>
                    <th>作者</th>
                    <td>${detail.author}</td>
                </tr>
                <tr>
                    <th>出版社</th>
                    <td>${detail.publish}</td>
                </tr>
                <tr>
                    <th>ISBN</th>
                    <td>${detail.isbn}</td>
                </tr>
                <tr>
                    <th>简介</th>
                    <td>${detail.introduction}</td>
                </tr>
                <tr>
                    <th>语言</th>
                    <td>${detail.language}</td>
                </tr>
                <tr>
                    <th>价格</th>
                    <td>${detail.price}</td>
                </tr>
                <tr>
                    <th>出版日期</th>
                    <td>${detail.pubdate}</td>
                </tr>
                <tr>
                    <th>分类号</th>
                    <td>${detail.classId}</td>
                </tr>
                <tr>
                    <th>状态</th>
                    <td>
                        <c:choose>
                            <c:when test="${detail.status == '在馆' && detail.number > 0}">
                                <span style="color:green;font-weight:bold;">在馆</span>
                            </c:when>
                            <c:when test="${detail.number <= 0 || detail.status == '全部借出'}">
                                <span style="color:red;font-weight:bold;">借出</span>
                            </c:when>
                            <c:otherwise>${detail.status}</c:otherwise>
                        </c:choose>
                    </td>
                </tr>
                <tr>
                    <th>馆藏位置</th>
                    <td>${detail.location}</td>
                </tr>
                <tr>
                    <th>书架编号</th>
                    <td>${detail.shelfNo}</td>
                </tr>
                <tr>
                    <th>可借数量</th>
                    <td>${detail.number}</td>
                </tr>
                <tr>
                    <th>读者评分</th>
                    <td><span class="rating-summary">★ <fmt:formatNumber value="${averageRating}" pattern="0.0"/></span>（${ratingCount} 人评分）</td>
                </tr>
                </tbody>
            </table>
        </div>
        <div class="panel-footer detail-actions">
            <c:choose>
                <c:when test="${detail.number > 0}">
                    <a href="lendbook.html?bookId=${detail.bookId}" class="btn btn-success btn-block">借阅此书</a>
                </c:when>
                <c:otherwise>
                    <button type="button" id="btnReserve" class="btn btn-warning btn-block" data-book-id="${detail.bookId}"
                            data-book-name="${detail.name}">预约此书</button>
                </c:otherwise>
            </c:choose>
            <button type="button" id="btnFavorite" class="btn ${favorite ? 'btn-default' : 'btn-warning'}"
                    data-book-id="${detail.bookId}" data-favorite="${favorite}">${favorite ? '已收藏，点击取消' : '收藏此书'}</button>
        </div>
    </div>

    <c:if test="${not empty succ}"><div class="alert alert-success">${succ}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

    <div class="panel panel-default">
        <div class="panel-heading"><strong>评论与评分</strong></div>
        <div class="panel-body">
            <form method="post" action="${pageContext.request.contextPath}/review">
                <input type="hidden" name="bookId" value="${detail.bookId}">
                <div class="form-group">
                    <label for="rating">评分</label>
                    <select class="form-control" id="rating" name="rating" required>
                        <c:forEach begin="1" end="5" var="score">
                            <option value="${score}" ${myReview.score == score ? 'selected' : ''}>${score} 分</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label for="content">评论内容</label>
                    <textarea class="form-control" id="content" name="content" rows="3" maxlength="1000" required
                              placeholder="分享你的阅读感受"><c:out value="${myReview.content}"/></textarea>
                </div>
                <button type="submit" class="btn btn-primary">${empty myReview ? '提交评论' : '更新评论'}</button>
            </form>
        </div>
        <div class="panel-body" style="border-top:1px solid #edf0f4;">
            <c:choose>
                <c:when test="${empty reviews}"><div class="text-center text-muted" style="padding:18px;">暂无评论，来发表第一条评论吧</div></c:when>
                <c:otherwise>
                    <c:forEach items="${reviews}" var="item">
                        <div class="review-item">
                            <div class="review-meta"><strong><c:out value="${item.readerName}"/></strong> · <fmt:formatDate value="${item.reviewTime}" pattern="yyyy-MM-dd HH:mm"/> <span class="review-score pull-right">${item.score} ★</span></div>
                            <div><c:out value="${item.content}"/></div>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    </div>

    <script>
        $(document).ready(function() {
            // 预约按钮点击事件
            $('#btnReserve').click(function() {
                var bookId = $(this).data('book-id');
                var bookName = $(this).data('book-name');

                $.ajax({
                    url: '${pageContext.request.contextPath}/reservation/add.html',
                    type: 'POST',
                    data: { bookId: bookId },
                    dataType: 'json',
                    success: function(response) {
                        if (response.ok) {
                            alert('预约成功！排队序号：' + response.queueNo);
                            // 预约成功后刷新页面以更新状态
                            location.reload();
                        } else {
                            alert('预约失败：' + response.msg);
                        }
                    },
                    error: function() {
                        alert('预约请求失败，请稍后重试');
                    }
                });
            });

            $('#btnFavorite').click(function() {
                var button = $(this);
                var action = button.attr('data-favorite') === 'true' ? 'remove' : 'add';
                $.ajax({
                    url: '${pageContext.request.contextPath}/favorite',
                    type: 'POST',
                    data: {bookId: button.data('book-id'), action: action},
                    dataType: 'json',
                    success: function(response) {
                        if (!response || !response.ok) {
                            alert(response && response.msg ? response.msg : '收藏操作失败');
                            return;
                        }
                        button.attr('data-favorite', response.favorite ? 'true' : 'false');
                        button.toggleClass('btn-default', response.favorite).toggleClass('btn-warning', !response.favorite);
                        button.text(response.favorite ? '已收藏，点击取消' : '收藏此书');
                    },
                    error: function() { alert('收藏请求失败，请稍后重试'); }
                });
            });
        });
    </script>

</body>
</html>
