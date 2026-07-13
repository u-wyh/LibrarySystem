<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 作用：管理员图书列表页，展示图书数据并提供查询、编辑、删除和导入入口。 --%>
<html>
<head>
    <title>图书管理</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <style>
        :root {
            --card-bg: rgba(255, 255, 255, 0.94);
            --line: #e9edf4;
            --text-main: #1f2d3d;
            --brand: #2d8cf0;
            --success: #23b26b;
            --warning: #f0a020;
            --danger: #e85b5b;
            --shadow: 0 16px 40px rgba(18, 33, 60, 0.12);
        }

        body {
            background: #f4f8ff;
            margin: 0;
            padding-top: 80px;
            color: var(--text-main);
            font-family: "Times New Roman", "SimSun", "宋体", serif;
        }

        .page-wrap { width: 94%; margin: 26px auto 0; }
        .table-card { background: var(--card-bg); border-radius: 16px; box-shadow: var(--shadow); border: 1px solid rgba(255,255,255,.75); overflow: hidden; }
        .card-head { padding: 18px 20px; border-bottom: 1px solid var(--line); display: flex; justify-content: space-between; align-items: center; gap: 14px; flex-wrap: wrap; }
        .card-title { margin: 0; font-size: 21px; font-weight: 700; letter-spacing: .2px; }
        .tool-group, .tool-form { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin: 0; }
        .tool-input, .tool-file { height: 38px; border-radius: 10px; border: 1px solid #d6ddea; padding: 0 12px; font-size: 14px; outline: none; transition: all .2s ease; background: #fff; }
        .tool-input { width: 160px; }
        .tool-file { width: 250px; padding: 6px; }
        .tool-input:focus, .tool-file:focus { border-color: #8bbcf6; box-shadow: 0 0 0 3px rgba(45,140,240,.15); }
        .btn-solid { height: 38px; border-radius: 10px; border: none; color: #fff; font-size: 14px; font-weight: 600; padding: 0 14px; display: inline-flex; align-items: center; justify-content: center; text-decoration: none; transition: transform .15s ease, box-shadow .15s ease, opacity .15s ease; }
        .btn-solid:hover { color: #fff; text-decoration: none; transform: translateY(-1px); opacity: .95; }
        .btn-mini { height: 30px; border-radius: 8px; font-size: 12px; padding: 0 10px; font-weight: 600; }
        .btn-brand { background: var(--brand); box-shadow: 0 6px 16px rgba(45,140,240,.28); }
        .btn-info2 { background: #4d94ff; box-shadow: 0 6px 16px rgba(77,148,255,.25); }
        .btn-success2 { background: var(--success); box-shadow: 0 6px 16px rgba(35,178,107,.25); }
        .btn-warning2 { background: var(--warning); box-shadow: 0 6px 16px rgba(240,160,32,.25); }
        .btn-danger2 { background: var(--danger); box-shadow: 0 6px 16px rgba(232,91,91,.25); }
        .card-body-pad { padding: 16px 20px 20px; }
        .table-shell { border: 1px solid var(--line); border-radius: 12px; overflow: hidden; background: #fff; }
        .table-modern { margin: 0; }
        .table-modern thead tr { background: linear-gradient(180deg, #f8fbff 0%, #f1f7ff 100%); }
        .table-modern th { border-bottom: 1px solid var(--line) !important; color: #425466; font-size: 15px; font-weight: 700; letter-spacing: .3px; padding: 13px 12px !important; white-space: nowrap; }
        .table-modern td { border-top: none !important; border-bottom: 1px solid #f1f4f8 !important; padding: 12px !important; vertical-align: middle !important; color: #2f3f4f; }
        .table-modern tbody tr:last-child td { border-bottom: none !important; }
        .table-modern tbody tr:hover { background: #f8fbff; }
        .stock-badge { display: inline-block; min-width: 34px; text-align: center; padding: 3px 9px; border-radius: 999px; font-size: 12px; font-weight: 700; background: #ecf7ff; color: #2d8cf0; }
        .stock-badge.low { background: #fff3e6; color: #d48806; }
        .flag-row { display: flex; gap: 4px; flex-wrap: wrap; }
        .flag-badge { display: inline-block; padding: 3px 8px; border-radius: 999px; font-size: 12px; font-weight: 700; }
        .flag-rec { background: #fff1f0; color: #cf1322; }
        .flag-empty { color: #9aa4b2; font-size: 12px; }
        .ops { display: flex; gap: 6px; flex-wrap: wrap; }
        .alert { border-radius: 10px; border: none; }
    </style>
    <script>
        $(function () {
            $('#header').load('admin_header.html');
        });
    </script>
</head>
<body>

<div id="header"></div>

<div class="page-wrap">
    <div class="table-card">
        <div class="card-head">
            <h3 class="card-title">图书列表</h3>
            <div class="tool-group">
                <form method="post" action="querybook.html" id="searchform" class="tool-form">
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
                    <button type="submit" class="btn-solid btn-info2">搜索</button>
                </form>
                <a href="book_add.html" class="btn-solid btn-brand">新增图书</a>
                <form method="post" action="book_import.html" enctype="multipart/form-data" class="tool-form">
                    <input type="file" name="file" accept=".csv,.xls,.xlsx" required class="tool-file">
                    <button type="submit" class="btn-solid btn-success2">批量导入</button>
                </form>
            </div>
        </div>

        <div class="card-body-pad">
            <c:if test="${!empty succ}">
                <div class="alert alert-success">${succ}</div>
            </c:if>
            <c:if test="${!empty error}">
                <div class="alert alert-danger">${error}</div>
            </c:if>
            <c:if test="${!empty errorDetail}">
                <div class="alert alert-warning">
                    <strong>导入错误明细：</strong>
                    <c:forEach items="${errorDetail}" var="err">
                        <div>${err}</div>
                    </c:forEach>
                </div>
            </c:if>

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
                        <th>状态</th>
                        <th>首页推荐</th>
                        <th>可借/总库</th>
                        <th>操作</th>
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
                            <td>
                                <c:choose>
                                    <c:when test="${book.status == '在馆'}"><span style="color:green;font-weight:bold;">在馆</span></c:when>
                                    <c:when test="${book.status == '全部借出' || book.number <= 0}"><span style="color:red;font-weight:bold;">借出</span></c:when>
                                    <c:when test="${book.status == '破损'}"><span style="color:orange;">破损</span></c:when>
                                    <c:when test="${book.status == '遗失'}"><span style="color:gray;">遗失</span></c:when>
                                    <c:otherwise>${book.status}</c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <div class="flag-row">
                                    <c:if test="${book.recommendFlag == 1}"><span class="flag-badge flag-rec">推荐</span></c:if>
                                    <c:if test="${book.recommendFlag != 1}"><span class="flag-empty">未推荐</span></c:if>
                                </div>
                            </td>
                            <td><span class="stock-badge ${book.number <= 3 ? 'low' : ''}"><c:out value="${book.number}"/></span> / <c:out value="${book.totalStock}"/></td>
                            <td>
                                <div class="ops">
                                    <a href="admin_book_detail.html?bookId=<c:out value='${book.bookId}'/>" class="btn-solid btn-info2 btn-mini">详情</a>
                                    <a href="updatebook.html?bookId=<c:out value='${book.bookId}'/>" class="btn-solid btn-warning2 btn-mini">编辑</a>
                                    <c:choose>
                                        <c:when test="${book.recommendFlag == 1}">
                                            <a href="book_recommend_flag.html?bookId=<c:out value='${book.bookId}'/>&enabled=0" class="btn-solid btn-warning2 btn-mini">取消推荐</a>
                                        </c:when>
                                        <c:otherwise>
                                            <a href="book_recommend_flag.html?bookId=<c:out value='${book.bookId}'/>&enabled=1" class="btn-solid btn-success2 btn-mini">首页推荐</a>
                                        </c:otherwise>
                                    </c:choose>
                                    <a href="deletebook.html?bookId=<c:out value='${book.bookId}'/>" class="btn-solid btn-danger2 btn-mini">删除</a>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

</body>
</html>
