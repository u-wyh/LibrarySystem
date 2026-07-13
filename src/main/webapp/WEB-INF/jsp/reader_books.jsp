<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 作用：读者图书浏览页，供读者检索图书并进入借阅流程。 --%>
<html>
<head>
    <title>全部图书</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('reader_header.html');
        });
    </script>
    <style>
        body {
            margin: 0;
            padding-top: 80px;
            background: #f4f8ff;
            font-family: "Times New Roman", "SimSun", "宋体", serif;
            color: #1f2d3d;
        }

        .page-wrap {
            width: 94%;
            margin: 26px auto 0;
        }

        .table-card {
            background: rgba(255, 255, 255, 0.94);
            border-radius: 16px;
            box-shadow: 0 16px 40px rgba(18, 33, 60, 0.12);
            border: 1px solid rgba(255, 255, 255, .75);
            overflow: hidden;
        }

        .card-head {
            padding: 18px 20px;
            border-bottom: 1px solid #e9edf4;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 14px;
            flex-wrap: wrap;
        }

        .card-title {
            margin: 0;
            font-size: 21px;
            font-weight: 700;
        }

        .tool-form {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
            margin: 0;
        }

        .tool-input {
            height: 38px;
            border-radius: 10px;
            border: 1px solid #d6ddea;
            padding: 0 12px;
            font-size: 14px;
            outline: none;
            transition: all .2s ease;
            background: #fff;
            width: 160px;
        }

        .tool-input:focus {
            border-color: #8bbcf6;
            box-shadow: 0 0 0 3px rgba(45, 140, 240, .15);
        }

        .btn-solid {
            height: 38px;
            border-radius: 10px;
            border: none;
            color: #fff;
            font-size: 14px;
            font-weight: 600;
            padding: 0 14px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: transform .15s ease, box-shadow .15s ease, opacity .15s ease;
            background: #4d94ff;
            box-shadow: 0 6px 16px rgba(77, 148, 255, .25);
        }

        .btn-solid:hover {
            color: #fff;
            text-decoration: none;
            transform: translateY(-1px);
            opacity: .95;
        }

        .card-body-pad {
            padding: 16px 20px 20px;
        }

        .table-shell {
            border: 1px solid #e9edf4;
            border-radius: 12px;
            overflow: hidden;
            background: #fff;
        }

        .table-modern {
            margin: 0;
            width: 100%;
        }

        .table-modern thead tr {
            background: linear-gradient(180deg, #f8fbff 0%, #f1f7ff 100%);
        }

        .table-modern th {
            border-bottom: 1px solid #e9edf4 !important;
            color: #425466;
            font-size: 13px;
            font-weight: 600;
            padding: 10px 8px !important;
            white-space: nowrap;
        }

        .table-modern td {
            border-top: none !important;
            border-bottom: 1px solid #f1f4f8 !important;
            padding: 8px !important;
            vertical-align: middle !important;
            color: #2f3f4f;
            font-size: 13px;
        }

        .table-modern tbody tr:last-child td {
            border-bottom: none !important;
        }

        .table-modern tbody tr:hover {
            background: #f8fbff;
        }

        .btn-mini {
            height: 28px;
            border-radius: 6px;
            font-size: 12px;
            padding: 0 8px;
            font-weight: 500;
            border: none;
            color: #fff;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 40px;
        }

        .btn-detail { background: #4d94ff; }
        .btn-lend { background: #23b26b; }
        .btn-return { background: #e85b5b; }
        .btn-reserve { background: #f0ad4e; }
        .btn-favorite { background: #f0ad4e; }
        .btn-favorite.active { background: #9aa7b4; }

        .badge-instock {
            display: inline-block;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 11px;
            font-weight: 500;
            color: #389e0d;
            background: #f6ffed;
            border: 1px solid #b7eb8f;
            white-space: nowrap;
        }

        .ops {
            display: flex;
            gap: 4px;
            flex-wrap: nowrap;
            align-items: center;
        }

        .alert {
            border-radius: 10px;
            border: none;
        }

        #smartResult {
            display: none;
            margin-top: 16px;
        }
        .smart-score {
            font-size: 11px;
            color: #999;
        }
    </style>
</head>
<body>

<div id="header"></div>

<div class="page-wrap">
    <div class="table-card">
        <div class="card-head">
            <h3 class="card-title">
                <c:choose>
                    <c:when test="${mode == 'reserve'}">
                        <a href="${pageContext.request.contextPath}/reservation/list.html" style="text-decoration:none;color:#666;margin-right:8px;">←</a>
                        查找可预约图书
                    </c:when>
                    <c:otherwise>全部图书</c:otherwise>
                </c:choose>
            </h3>
            <form method="post" action="reader_querybook_do.html" id="searchform" class="tool-form">
                <select class="tool-input" id="classId" name="classId">
                    <option value="">全部种类</option>
                    <option value="1" ${classId == 1 ? 'selected' : ''}>马克思主义</option>
                    <option value="2" ${classId == 2 ? 'selected' : ''}>哲学</option>
                    <option value="3" ${classId == 3 ? 'selected' : ''}>社会科学总论</option>
                    <option value="4" ${classId == 4 ? 'selected' : ''}>政治法律</option>
                    <option value="5" ${classId == 5 ? 'selected' : ''}>军事</option>
                    <option value="6" ${classId == 6 ? 'selected' : ''}>经济</option>
                    <option value="7" ${classId == 7 ? 'selected' : ''}>文化</option>
                    <option value="8" ${classId == 8 ? 'selected' : ''}>语言</option>
                    <option value="9" ${classId == 9 ? 'selected' : ''}>文学</option>
                    <option value="10" ${classId == 10 ? 'selected' : ''}>艺术</option>
                    <option value="11" ${classId == 11 ? 'selected' : ''}>历史地理</option>
                    <option value="12" ${classId == 12 ? 'selected' : ''}>自然科学总论</option>
                    <option value="13" ${classId == 13 ? 'selected' : ''}>数理科学和化学</option>
                    <option value="14" ${classId == 14 ? 'selected' : ''}>天文学、地球科学</option>
                    <option value="15" ${classId == 15 ? 'selected' : ''}>生物科学</option>
                    <option value="16" ${classId == 16 ? 'selected' : ''}>医药、卫生</option>
                    <option value="17" ${classId == 17 ? 'selected' : ''}>农业科学</option>
                    <option value="18" ${classId == 18 ? 'selected' : ''}>工业技术</option>
                    <option value="19" ${classId == 19 ? 'selected' : ''}>交通运输</option>
                    <option value="20" ${classId == 20 ? 'selected' : ''}>航空、航天</option>
                    <option value="21" ${classId == 21 ? 'selected' : ''}>环境科学</option>
                    <option value="22" ${classId == 22 ? 'selected' : ''}>综合</option>
                </select>
                <input type="text" class="tool-input" placeholder="作者" id="author" name="author" value="${author}">
                <input type="text" class="tool-input" placeholder="书名" id="bookName" name="bookName" value="${bookName}">
                <c:if test="${mode == 'reserve'}"><input type="hidden" name="mode" value="reserve"></c:if>
                <button type="submit" class="btn-solid">搜索</button>
                <button type="button" class="btn-solid" style="background:#5563DE;box-shadow:0 6px 16px rgba(85,99,222,0.25);" onclick="smartSearch()">🧠 智能搜索</button>
            </form>
        </div>

        <div class="card-body-pad">
            <c:if test="${!empty succ}">
                <div class="alert alert-success">${succ}</div>
            </c:if>
            <c:if test="${!empty error}">
                <div class="alert alert-danger">${error}</div>
            </c:if>

            <c:if test="${mode == 'reserve'}">
                <div style="background:#fffbe6;border:1px solid #ffe58f;border-radius:8px;padding:10px 16px;margin-bottom:16px;font-size:13px;color:#666;">
                    📌 图书借出时可点击 <span style="display:inline-block;background:#f0ad4e;color:#fff;border-radius:4px;padding:0 8px;font-size:11px;font-weight:500;">预约</span> 排队等候；
                    有在馆副本的图书可直接借阅。
                    <a href="${pageContext.request.contextPath}/reservation/list.html" style="margin-left:8px;">我的预约 →</a>
                </div>
            </c:if>

            <div class="table-shell table-responsive" id="smartResult" style="display:none;">
                <table class="table table-modern">
                    <thead><tr><th colspan="9" style="background:#5563DE;color:#fff;">🧠 智能语义搜索结果</th></tr></thead>
                    <tbody id="smartResultBody"></tbody>
                </table>
            </div>

            <div class="table-shell table-responsive">
                <table class="table table-modern">
                    <thead>
                    <tr>
                        <th>书名</th>
                        <th>作者</th>
                        <th>出版社</th>
                        <th>种类</th>
                        <th>ISBN</th>
                        <th>价格</th>
                        <th>剩余数量</th>
                        <th>收藏</th>
                        <th>借还</th>
                        <th>详情</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${books}" var="book">
                        <tr>
                            <td><c:out value="${book.name}"/></td>
                            <td><c:out value="${book.author}"/></td>
                            <td><c:out value="${book.publish}"/></td>
                            <td>
                                <c:choose>
                                    <c:when test="${book.classId == 1}">马克思主义</c:when>
                                    <c:when test="${book.classId == 2}">哲学</c:when>
                                    <c:when test="${book.classId == 3}">社会科学总论</c:when>
                                    <c:when test="${book.classId == 4}">政治法律</c:when>
                                    <c:when test="${book.classId == 5}">军事</c:when>
                                    <c:when test="${book.classId == 6}">经济</c:when>
                                    <c:when test="${book.classId == 7}">文化</c:when>
                                    <c:when test="${book.classId == 8}">语言</c:when>
                                    <c:when test="${book.classId == 9}">文学</c:when>
                                    <c:when test="${book.classId == 10}">艺术</c:when>
                                    <c:when test="${book.classId == 11}">历史地理</c:when>
                                    <c:when test="${book.classId == 12}">自然科学总论</c:when>
                                    <c:when test="${book.classId == 13}">数理科学和化学</c:when>
                                    <c:when test="${book.classId == 14}">天文学、地球科学</c:when>
                                    <c:when test="${book.classId == 15}">生物科学</c:when>
                                    <c:when test="${book.classId == 16}">医药、卫生</c:when>
                                    <c:when test="${book.classId == 17}">农业科学</c:when>
                                    <c:when test="${book.classId == 18}">工业技术</c:when>
                                    <c:when test="${book.classId == 19}">交通运输</c:when>
                                    <c:when test="${book.classId == 20}">航空、航天</c:when>
                                    <c:when test="${book.classId == 21}">环境科学</c:when>
                                    <c:when test="${book.classId == 22}">综合</c:when>
                                    <c:otherwise>-</c:otherwise>
                                </c:choose>
                            </td>
                            <td><c:out value="${book.isbn}"/></td>
                            <td>￥<c:out value="${book.price}"/></td>
                            <td><c:out value="${book.number}"/></td>
                            <td>
                                <c:set var="isFavorite" value="${favoriteBookMap[book.bookId] == true}"/>
                                <button type="button" class="btn-mini btn-favorite ${isFavorite ? 'active' : ''}"
                                        data-book-id="${book.bookId}" data-favorite="${isFavorite}">${isFavorite ? '已收藏' : '收藏'}</button>
                            </td>
                            <c:set var="hasLend" value="false"/>
                            <c:forEach var="lend" items="${myLendList}">
                                <c:if test="${lend eq book.bookId}">
                                    <c:set var="hasLend" value="true"/>
                                </c:if>
                            </c:forEach>
                            <td>
                                <div class="ops">
                                    <c:if test="${hasLend}">
                                        <a href="returnbook.html?serNum=<c:out value='${myActiveLends[book.bookId]}'/>" class="btn-mini btn-return">归还</a>
                                    </c:if>
                                    <c:if test="${book.number > 0}">
                                        <c:choose>
                                            <c:when test="${mode == 'reserve'}">
                                                <span class="badge-instock">在馆</span>
                                            </c:when>
                                            <c:otherwise>
                                                <a href="lendbook.html?bookId=<c:out value='${book.bookId}'/>" class="btn-mini btn-lend">借阅</a>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>
                                    <c:if test="${book.number == 0}">
                                        <button type="button" class="btn-mini btn-reserve" data-book-id="${book.bookId}" data-book-name="${book.name}">预约</button>
                                    </c:if>
                                </div>
                            </td>
                            <td>
                                <a href="reader_book_detail.html?bookId=<c:out value='${book.bookId}'/>" class="btn-mini btn-detail">详情</a>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script>
    $(document).ready(function() {
        $('.btn-reserve').click(function() {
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

        $('.btn-favorite').click(function() {
            var button = $(this);
            var action = button.attr('data-favorite') === 'true' ? 'remove' : 'add';
            $.ajax({
                url: '${pageContext.request.contextPath}/favorite',
                type: 'POST',
                data: { bookId: button.data('book-id'), action: action },
                dataType: 'json',
                success: function(response) {
                    if (!response || !response.ok) {
                        alert(response && response.msg ? response.msg : '收藏操作失败');
                        return;
                    }
                    button.attr('data-favorite', response.favorite ? 'true' : 'false');
                    button.toggleClass('active', response.favorite);
                    button.text(response.favorite ? '已收藏' : '收藏');
                },
                error: function() { alert('收藏请求失败，请稍后重试'); }
            });
        });
    });

    function smartSearch() {
        var query = $('#bookName').val() || $('#author').val();
        if (!query || query.trim() === '') {
            alert('请输入搜索关键词');
            return;
        }

        $('#smartResult').show();
        $('#smartResultBody').html('<tr><td colspan="9" style="text-align:center;color:#999;">搜索中...</td></tr>');

        $.ajax({
            url: '${pageContext.request.contextPath}/ai/search',
            type: 'GET',
            data: { q: query.trim(), limit: 20 },
            dataType: 'json',
            timeout: 15000,
            success: function(res) {
                if (!res.success || !res.books || res.books.length === 0) {
                    $('#smartResultBody').html('<tr><td colspan="9" style="text-align:center;color:#999;">未找到相关图书</td></tr>');
                    return;
                }

                var html = '';
                for (var i = 0; i < res.books.length; i++) {
                    var b = res.books[i];
                    html += '<tr>';
                    html += '<td><a href="reader_book_detail.html?bookId=' + b.bookId + '" style="color:#5563DE;">' + esc(b.name) + '</a></td>';
                    html += '<td>' + esc(b.author || '') + '</td>';
                    html += '<td>' + esc(b.publish || '') + '</td>';
                    html += '<td>' + esc(b.className || '') + '</td>';
                    html += '<td>-</td>';
                    html += '<td>-</td>';
                    html += '<td>-</td>';
                    html += '<td><span class="smart-score">相关度 ' + (b.score ? parseFloat(b.score).toFixed(2) : '-') + '</span></td>';
                    html += '<td><a href="reader_book_detail.html?bookId=' + b.bookId + '" class="btn-mini btn-detail">详情</a></td>';
                    html += '</tr>';
                }
                $('#smartResultBody').html(html);
            },
            error: function() {
                $('#smartResultBody').html('<tr><td colspan="9" style="text-align:center;color:#ff4d4f;">请求失败，请稍后重试</td></tr>');
            }
        });
    }

    function esc(s) { if (!s) return ''; return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
</script>

</body>
</html>
