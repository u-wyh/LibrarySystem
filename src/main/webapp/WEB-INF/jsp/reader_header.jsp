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
                <li><a href="${pageContext.request.contextPath}/favorites.html">我的收藏</a></li>
                <li><a href="${pageContext.request.contextPath}/rank">热门榜单</a></li>
                <li><a href="${pageContext.request.contextPath}/mylend.html">我的借还</a></li>
                <li><a href="${pageContext.request.contextPath}/reservation/list.html">我的预约</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_purchase.html">图书荐购</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_credit.html">我的信用</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_annual_report.html">年度报告</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_announcements.html">公告</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_info.html">个人信息</a></li>
                <li><a href="${pageContext.request.contextPath}/reader_repasswd.html">密码修改</a></li>
                <li><a href="${pageContext.request.contextPath}/chat.html" style="color:#FFD700;font-weight:600;">🤖 AI 助手</a></li>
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
        <a href="${pageContext.request.contextPath}/logout.html" class="header-btn">退出</a>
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

<!-- ==================== AI 助手悬浮小窗 ==================== -->
<style>
.ai-float-btn{position:fixed;bottom:30px;right:30px;z-index:99999;width:56px;height:56px;border-radius:50%;background:linear-gradient(135deg,#5563DE 0%,#74ABE2 100%);color:#fff;border:none;font-size:24px;cursor:pointer;box-shadow:0 4px 20px rgba(85,99,222,0.4);transition:all .3s ease;display:flex;align-items:center;justify-content:center}
.ai-float-btn:hover{transform:scale(1.1);box-shadow:0 6px 28px rgba(85,99,222,0.6)}
.ai-float-btn .badge-dot{position:absolute;top:2px;right:2px;width:12px;height:12px;background:#52c41a;border-radius:50%;border:2px solid #fff}
.ai-widget{position:fixed;bottom:96px;right:30px;z-index:99998;width:380px;height:520px;background:#fff;border-radius:16px;box-shadow:0 8px 40px rgba(0,0,0,0.18);display:none;flex-direction:column;overflow:hidden;animation:slideUp .3s ease}
.ai-widget.open{display:flex}
@keyframes slideUp{from{opacity:0;transform:translateY(20px)}to{opacity:1;transform:translateY(0)}}
.ai-widget-header{background:linear-gradient(135deg,#5563DE 0%,#74ABE2 100%);color:#fff;padding:12px 16px;display:flex;justify-content:space-between;align-items:center;flex-shrink:0}
.ai-widget-header h4{margin:0;font-size:14px;font-weight:600}
.ai-widget-header .close-btn{background:none;border:none;color:#fff;font-size:18px;cursor:pointer;opacity:.8;padding:0 4px}
.ai-widget-header .close-btn:hover{opacity:1}
.ai-widget-body{flex:1;padding:12px 14px;overflow-y:auto;background:#f8f9fb}
.ai-widget-input-area{padding:8px 12px;border-top:1px solid #e8e8e8;background:#fafafa;display:flex;gap:6px;flex-shrink:0}
.ai-widget-input-area input{flex:1;padding:8px 12px;border:1px solid #d9d9d9;border-radius:8px;font-size:13px;outline:none}
.ai-widget-input-area input:focus{border-color:#5563DE}
.ai-widget-input-area button{padding:8px 12px;background:#5563DE;color:#fff;border:none;border-radius:8px;font-size:13px;cursor:pointer;flex-shrink:0}
.ai-widget-input-area button:disabled{background:#b0b0b0}
.w-msg{margin-bottom:8px;display:flex}
.w-msg.user{justify-content:flex-end}
.w-msg.bot{justify-content:flex-start}
.w-bubble{max-width:85%;padding:8px 12px;border-radius:12px;font-size:13px;line-height:1.5}
.w-bubble.user{background:#5563DE;color:#fff;border-bottom-right-radius:4px}
.w-bubble.bot{background:#e8ecf1;color:#333;border-bottom-left-radius:4px}
.w-book-item{padding:4px 0;border-top:1px solid #d0d5dd}
.w-book-item:first-of-type{border-top:none;padding-top:0}
.w-book-title a{color:#5563DE;text-decoration:none;font-weight:600}
.w-book-meta{font-size:11px;color:#7a8494}
.w-spinner{display:inline-block;width:12px;height:12px;border:2px solid #ccc;border-top-color:#5563DE;border-radius:50%;animation:w-spin .8s linear infinite;vertical-align:middle;margin-right:4px}
@keyframes w-spin{to{transform:rotate(360deg)}}
.w-empty{text-align:center;padding:40px 10px;color:#999;font-size:13px}
</style>
<button class="ai-float-btn" id="aiFloatBtn" onclick="toggleWidget()" title="AI 助手">🤖<span class="badge-dot"></span></button>
<div class="ai-widget" id="aiWidget">
  <div class="ai-widget-header"><h4>AI 助手 · 小图</h4><div style="display:flex;gap:8px;align-items:center;"><a href="${pageContext.request.contextPath}/chat.html" target="_blank" style="color:#fff;font-size:12px;text-decoration:none;opacity:0.9;" title="打开全屏对话">⛶ 全屏</a><button class="close-btn" onclick="toggleWidget()">&times;</button></div></div>
  <div class="ai-widget-body" id="aiWidgetBody"><div class="w-empty" id="widgetEmpty"><div style="font-size:28px;margin-bottom:6px;">📚</div><p>搜书 · 借书 · 还书，直接跟我说～<br><br><em style="font-size:12px;">试试说：<br>"借操作系统导论"<br>"我有哪几本书"<br>"水浒传讲了什么"</em></p></div></div>
  <div class="ai-widget-input-area">
    <input type="text" id="widgetInput" placeholder="搜书、借书、还书..." maxlength="200" onkeydown="if(event.key==='Enter') sendWidgetMsg()">
    <button id="widgetMicBtn" onclick="startWidgetVoice()" title="语音输入" style="background:#34c759;padding:8px 10px;font-size:16px;border:none;border-radius:8px;color:#fff;cursor:pointer;flex-shrink:0;">🎤</button>		    <button id="widgetSendBtn" onclick="sendWidgetMsg()">发送</button>
  </div>
</div>
<script>
var aiContextPath='${pageContext.request.contextPath}';
var widgetInput=document.getElementById('widgetInput'),widgetBody=document.getElementById('aiWidgetBody'),widgetSendBtn=document.getElementById('widgetSendBtn'),widgetEmpty=document.getElementById('widgetEmpty'),wMsgId=0,widgetRec=null,widgetListening=false,widgetAccum='';
function toggleWidget(){var w=document.getElementById('aiWidget'),o=w.className.indexOf('open')>=0;w.className='ai-widget'+(o?'':' open');if(!o)setTimeout(function(){widgetInput.focus()},200)}
function startWidgetVoice(){var btn=document.getElementById('widgetMicBtn');if(widgetRec){widgetListening=false;try{widgetRec.stop()}catch(e){}return;}if(!window.isSecureContext){addWMsg('bot','<span style="color:#999;font-size:12px;">当前页面不是 HTTPS，浏览器会禁止语音识别。请使用 HTTPS 域名访问，或先使用文字输入。</span>');return;}if(!window.SpeechRecognition&&!window.webkitSpeechRecognition){addWMsg('bot','<span style="color:#999;font-size:12px;">当前浏览器不支持语音识别，请使用 Chrome 或 Edge 浏览器。</span>');return;}btn.textContent='🔴';widgetAccum='';try{var rec=new(window.SpeechRecognition||window.webkitSpeechRecognition)();rec.lang='zh-CN';rec.interimResults=true;rec.continuous=true;rec.onresult=function(e){for(var i=e.resultIndex;i<e.results.length;i++){if(e.results[i].isFinal)widgetAccum+=e.results[i][0].transcript;}if(widgetAccum)widgetInput.value=widgetAccum;};rec.onend=function(){if(widgetListening){try{rec.start()}catch(e){}}else{btn.textContent='🎤';widgetRec=null;if(widgetAccum.trim()){widgetInput.value=widgetAccum;sendWidgetMsg();}}};rec.onerror=function(e){btn.textContent='🎤';widgetRec=null;widgetListening=false;var reason=e&&e.error?e.error:'';var tip='语音识别启动失败，请检查麦克风权限。';if(reason==='not-allowed'||reason==='service-not-allowed')tip='浏览器没有麦克风权限，或当前页面不是 HTTPS。请允许麦克风权限后重试。';else if(reason==='no-speech')tip='没有识别到语音，请靠近麦克风后重试。';else if(reason==='network')tip='语音识别服务连接失败，请检查浏览器网络或改用文字输入。';addWMsg('bot','<span style="color:#999;font-size:12px;">'+tip+'</span>');};widgetRec=rec;widgetListening=true;rec.start();}catch(e){btn.textContent='🎤';widgetRec=null;widgetListening=false;addWMsg('bot','<span style="color:#999;font-size:12px;">语音识别无法启动，请确认使用 HTTPS 页面并允许麦克风权限。</span>');}}
function sendWidgetMsg(){var msg=widgetInput.value.trim();if(!msg)return;if(widgetEmpty)widgetEmpty.style.display='none';addWMsg('user',msg);widgetInput.value='';widgetSendBtn.disabled=true;wMsgId++;var lid='wl'+wMsgId;addWMsg('bot','<span id="'+lid+'"><span class="w-spinner"></span>思考中...</span>');
$.ajax({url:aiContextPath+'/ai/chat',type:'POST',data:{message:msg},dataType:'json',timeout:60000,
success:function(r){rmLoader(lid);if(!r.success){addWMsg('bot','<span style="color:#999;font-size:13px;">'+(r.error||'出错了')+'</span>');widgetSendBtn.disabled=false;return;}
if(r.intent==='myLends'){addWMsg('bot','<span>'+(r.reply||'')+'</span>');setTimeout(fetchWLends,200);widgetSendBtn.disabled=false;return;}
var h='<div>'+(r.reply||'')+'</div>';if(r.books&&r.books.length>0){h+='<div style="border-top:1px solid #d0d5dd;padding-top:4px;margin-top:4px;">';for(var i=0;i<Math.min(r.books.length,5);i++){var b=r.books[i];h+='<div class="w-book-item"><span class="w-book-title"><a href="reader_book_detail.html?bookId='+b.bookId+'" target="_blank">'+esc(b.name)+'</a></span> <span class="w-book-meta">'+(b.author||'')+'</span></div>';}if(r.books.length>5)h+='<div style="font-size:11px;color:#999;">还有'+(r.books.length-5)+'本...</div>';h+='</div>';}
addWMsg('bot',h);widgetSendBtn.disabled=false;},
error:function(x,s){rmLoader(lid);var m=(x.responseJSON&&x.responseJSON.error)?x.responseJSON.error:'请求失败';if(s==='timeout')m='请求超时';else if(x.status===401)m='登录已过期，请重新登录';else if(x.status===403)m='没有 AI 助手权限';else if(x.status>=500)m='AI 接口异常，请稍后再试';addWMsg('bot','<span style="color:#999;font-size:13px;">'+m+'</span>');widgetSendBtn.disabled=false;}});}
function addWMsg(r,h){var d=document.createElement('div');d.className='w-msg '+r;var b=document.createElement('div');b.className='w-bubble '+r;b.innerHTML=h;d.appendChild(b);widgetBody.appendChild(d);widgetBody.scrollTop=widgetBody.scrollHeight;}
function rmLoader(id){var e=document.getElementById(id);if(e){var p=e.closest('.w-msg');if(p)p.remove();}}
function esc(s){if(!s)return '';return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function fetchWLends(){wMsgId++;var lid='wl'+wMsgId;addWMsg('bot','<span id="'+lid+'"><span class="w-spinner"></span>查询中...</span>');$.ajax({url:aiContextPath+'/ai/myLends',type:'GET',dataType:'json',timeout:10000,success:function(r){rmLoader(lid);if(!r.success||!r.books||!r.books.length){addWMsg('bot','没有未归还的图书');return;}var h='<div style="border-top:1px solid #d0d5dd;padding-top:4px;">';for(var i=0;i<r.books.length;i++){var b=r.books[i];h+='<div style="padding:3px 0;font-size:12px;"><span style="font-weight:600;">'+esc(b.bookName)+'</span>';if(b.overdueDays>0)h+=' <span style="color:#ff4d4f;">逾期'+b.overdueDays+'天</span>';h+='</div>';}h+='</div>';addWMsg('bot',h);},error:function(){rmLoader(lid);}});}
</script>
