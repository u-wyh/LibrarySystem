<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 作用：读者端公共头部模板，统一读者侧导航与个人中心入口。 --%>
<c:if test="${empty readercard}">
    <script>
        window.top.location.href = '${pageContext.request.contextPath}/login.html';
    </script>
</c:if>
<style>
    .custom-header {
        position: fixed;
        z-index: 999;
        width: 100%;
        height: 80px;
        top: 0;
        left: 0;
        background: rgba(255,255,255,0.85);
        backdrop-filter: blur(15px);
        -webkit-backdrop-filter: blur(15px);
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 0 50px;
        box-shadow: 0 4px 20px rgba(0,0,0,0.15);
        border-bottom: 1px solid rgba(37,198,252,0.1);
    }
    .header-left {
        display: flex;
        align-items: center;
    }
    .header-center {
        flex: 1;
        display: flex;
        justify-content: center;
        position: relative;
        margin: 0 20px;
        max-width: calc(100% - 550px);
        min-width: 0;
    }
    .menu-scroll-container {
        position: relative;
        width: 100%;
        max-width: 600px;
        overflow: hidden;
    }
    .menu-scroll-container::before,
    .menu-scroll-container::after {
        content: '';
        position: absolute;
        top: 0;
        bottom: 0;
        width: 30px;
        z-index: 10;
        pointer-events: none;
        opacity: 0;
        transition: opacity 0.3s ease;
    }
    .menu-scroll-container::before {
        left: 0;
        background: linear-gradient(to right, rgba(255,255,255,0.95), transparent);
    }
    .menu-scroll-container::after {
        right: 0;
        background: linear-gradient(to left, rgba(255,255,255,0.95), transparent);
    }
    .menu-scroll-container.show-left-shadow::before {
        opacity: 1;
    }
    .menu-scroll-container.show-right-shadow::after {
        opacity: 1;
    }
    .header-menu {
        list-style: none;
        margin: 0;
        padding: 10px 0;
        display: flex;
        gap: 6px;
        overflow-x: auto;
        scroll-behavior: smooth;
        -webkit-overflow-scrolling: touch;
        scrollbar-width: none;
        -ms-overflow-style: none;
        white-space: nowrap;
    }
    .header-menu::-webkit-scrollbar {
        display: none;
    }
    .header-menu li {
        flex-shrink: 0;
    }
    .header-menu a {
        color: #666;
        text-decoration: none;
        font-size: 14px;
        font-weight: 500;
        padding: 10px 18px;
        border-radius: 25px;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        position: relative;
        overflow: hidden;
        display: inline-block;
        white-space: nowrap;
    }
    .header-right {
        display: flex;
        align-items: center;
        gap: 15px;
        flex-shrink: 0;
    }
    .header-logo {
        height: 55px;
        width: auto;
        cursor: default;
        margin-right: 15px;
        transition: transform 0.3s ease;
    }
    .header-logo:hover {
        transform: scale(1.05);
    }
    .header-title {
        font-family: "Microsoft YaHei", "PingFang SC", sans-serif;
        font-size: 26px;
        font-weight: 600;
        color: #25c6fc;
        white-space: nowrap;
        letter-spacing: 1px;
        transition: all 0.3s ease;
    }
    .header-title:hover {
        color: #1aa0d6;
        text-decoration: none;
    }
    .header-menu a::before {
        content: '';
        position: absolute;
        top: 0;
        left: 0;
        width: 100%;
        height: 100%;
        background: rgba(37,198,252,0.1);
        border-radius: 25px;
        transform: scale(0);
        transition: transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        z-index: 0;
    }
    .header-menu a:hover::before {
        transform: scale(1);
    }
    .header-menu a:hover {
        color: #25c6fc;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(37,198,252,0.15);
    }
    .header-menu a.active {
        background: rgba(37,198,252,0.15);
        color: #25c6fc;
        font-weight: 600;
        box-shadow: 0 4px 12px rgba(37,198,252,0.15);
    }
    .header-menu a.active::before {
        display: none;
    }
    .header-user {
        color: #333;
        text-decoration: none;
        font-size: 14px;
        font-weight: 500;
        padding: 8px 12px;
        border-radius: 20px;
        transition: all 0.3s ease;
        background: rgba(37,198,252,0.08);
        white-space: nowrap;
        flex-shrink: 0;
    }
    .header-user:hover {
        background: rgba(37,198,252,0.15);
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(37,198,252,0.15);
    }
    .header-btn {
        color: white;
        background: #25c6fc;
        border: none;
        padding: 8px 16px;
        border-radius: 25px;
        cursor: pointer;
        font-size: 14px;
        font-weight: 500;
        text-decoration: none;
        transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        white-space: nowrap;
        flex-shrink: 0;
    }
    .header-btn:hover {
        background: #1aa0d6;
        transform: translateY(-2px);
        box-shadow: 0 6px 20px rgba(37,198,252,0.4);
    }
    .header-btn:active {
        transform: translateY(0);
    }
</style>
<nav class="custom-header" role="navigation">
    <div class="header-left">
        <img src="${pageContext.request.contextPath}/static/img/logo.png" alt="Logo" class="header-logo" onclick="return false;">
        <a href="${pageContext.request.contextPath}/reader_main.html" class="header-title">上海大学图书管理系统</a>
    </div>
    <div class="header-center">
        <div class="menu-scroll-container" id="menuScrollContainer">
            <ul class="header-menu" id="headerMenu">
                <li><a href="${pageContext.request.contextPath}/reader_books.html">图书查询</a></li>
                <li><a href="${pageContext.request.contextPath}/mylend.html">我的借还</a></li>
                <li><a href="${pageContext.request.contextPath}/reservation/list.html">我的预约</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_credit.html">我的信用</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_annual_report.html">年度报告</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_announcements.html">公告</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_info.html">个人信息</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_repasswd.html">密码修改</a></li>
            </ul>
        </div>
    </div>
    <div class="header-right">
        <a href="${pageContext.request.contextPath}/reader_messages.html" class="header-user" style="position:relative;">
            <span class="glyphicon glyphicon-envelope"></span> 消息
            <span id="unreadBadge" style="display:none; position:absolute; top:-2px; right:-6px;
                background:#e74c3c; color:#fff; border-radius:9px; font-size:11px;
                padding:1px 6px; min-width:18px; text-align:center;">0</span>
        </a>
        <span class="header-user">${readercard.name}</span>
        <a href="${pageContext.request.contextPath}/login.html" class="header-btn">退出</a>
    </div>
</nav>
<script>
    $(function () {
        var currentPath = window.location.pathname;
        var currentFile = currentPath.substring(currentPath.lastIndexOf('/') + 1);
        var $menu = $('#headerMenu');
        var $container = $('#menuScrollContainer');
        var $activeItem = null;

        $('.header-menu a').each(function () {
            var href = $(this).attr('href');
            var hrefFile = href.substring(href.lastIndexOf('/') + 1);
            if (currentFile === hrefFile || currentPath.indexOf(href) !== -1) {
                $(this).addClass('active');
                $activeItem = $(this).parent();
            }
        });

        // 异步加载未读消息数量
        $.getJSON('${pageContext.request.contextPath}/api/unread_count.html', function (res) {
            if (res && res.loggedIn && res.count > 0) {
                $('#unreadBadge').text(res.count).show();
            }
        });

        setInterval(function () {
            $.getJSON('${pageContext.request.contextPath}/api/sessionStatus', function (res) {
                if (!res || !res.loggedIn || res.identity !== 'READER') {
                    window.top.location.href = '${pageContext.request.contextPath}/login.html';
                }
            }).fail(function () {
                window.top.location.href = '${pageContext.request.contextPath}/login.html';
            });
        }, 30000);

        // 更新滚动阴影效果
        function updateScrollShadows() {
            var scrollLeft = $menu.scrollLeft();
            var maxScroll = $menu[0].scrollWidth - $menu[0].clientWidth;

            $container.toggleClass('show-left-shadow', scrollLeft > 5);
            $container.toggleClass('show-right-shadow', scrollLeft < maxScroll - 5);
        }

        // 将当前选中的菜单项滚动到可视区域中央
        function scrollActiveToCenter() {
            if (!$activeItem || !$activeItem.length) return;

            var containerWidth = $menu.width();
            var itemLeft = $activeItem.position().left;
            var itemWidth = $activeItem.outerWidth();
            var scrollLeft = $menu.scrollLeft();

            // 计算目标滚动位置，使活动项居中
            var targetScroll = scrollLeft + itemLeft - (containerWidth - itemWidth) / 2;

            $menu.animate({
                scrollLeft: targetScroll
            }, 300);
        }

        // 监听滚动事件更新阴影
        $menu.on('scroll', function() {
            updateScrollShadows();
        });

        // 支持鼠标拖拽滚动
        var isDown = false;
        var startX;
        var scrollLeft;

        $menu.on('mousedown', function(e) {
            isDown = true;
            $menu.css('cursor', 'grabbing');
            startX = e.pageX - $menu.offset().left;
            scrollLeft = $menu.scrollLeft();
        });

        $menu.on('mouseleave mouseup', function() {
            isDown = false;
            $menu.css('cursor', 'grab');
        });

        $menu.on('mousemove', function(e) {
            if (!isDown) return;
            e.preventDefault();
            var x = e.pageX - $menu.offset().left;
            var walk = (x - startX) * 2;
            $menu.scrollLeft(scrollLeft - walk);
        });

        // 初始化
        $menu.css('cursor', 'grab');
        updateScrollShadows();

        // 延迟滚动选中项到中央
        setTimeout(scrollActiveToCenter, 100);

        // 窗口大小改变时更新
        $(window).on('resize', function() {
            updateScrollShadows();
        });
    });
</script>
