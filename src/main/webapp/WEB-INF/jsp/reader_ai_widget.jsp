<%-- 作用：AI 助手悬浮小窗，可在所有读者页面随时唤起。
      通过 reader_header.jsp 的 <jsp:include> 引入。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<style>
    /* 悬浮按钮 */
    .ai-float-btn {
        position: fixed;
        bottom: 30px;
        right: 30px;
        z-index: 99999;
        width: 56px;
        height: 56px;
        border-radius: 50%;
        background: linear-gradient(135deg, #5563DE 0%, #74ABE2 100%);
        color: #fff;
        border: none;
        font-size: 24px;
        cursor: pointer;
        box-shadow: 0 4px 20px rgba(85,99,222,0.4);
        transition: all 0.3s ease;
        display: flex;
        align-items: center;
        justify-content: center;
    }
    .ai-float-btn:hover {
        transform: scale(1.1);
        box-shadow: 0 6px 28px rgba(85,99,222,0.6);
    }
    .ai-float-btn .badge-dot {
        position: absolute;
        top: 2px;
        right: 2px;
        width: 12px;
        height: 12px;
        background: #52c41a;
        border-radius: 50%;
        border: 2px solid #fff;
    }

    /* 小窗面板 */
    .ai-widget {
        position: fixed;
        bottom: 96px;
        right: 30px;
        z-index: 99998;
        width: 380px;
        height: 540px;
        background: #fff;
        border-radius: 16px;
        box-shadow: 0 8px 40px rgba(0,0,0,0.18);
        display: none;
        flex-direction: column;
        overflow: hidden;
        animation: slideUp 0.3s ease;
    }
    .ai-widget.open { display: flex; }
    @keyframes slideUp {
        from { opacity: 0; transform: translateY(20px); }
        to { opacity: 1; transform: translateY(0); }
    }

    .ai-widget-header {
        background: linear-gradient(135deg, #5563DE 0%, #74ABE2 100%);
        color: #fff;
        padding: 14px 18px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-shrink: 0;
    }
    .ai-widget-header h4 { margin: 0; font-size: 15px; font-weight: 600; }
    .ai-widget-header .close-btn {
        background: none; border: none; color: #fff; font-size: 20px;
        cursor: pointer; opacity: 0.8; padding: 0 4px;
    }
    .ai-widget-header .close-btn:hover { opacity: 1; }

    .ai-widget-body {
        flex: 1;
        padding: 14px 16px;
        overflow-y: auto;
        background: #f8f9fb;
    }

    .ai-widget-input-area {
        padding: 10px 14px;
        border-top: 1px solid #e8e8e8;
        background: #fafafa;
        display: flex;
        gap: 8px;
        flex-shrink: 0;
    }
    .ai-widget-input-area input {
        flex: 1;
        padding: 8px 12px;
        border: 1px solid #d9d9d9;
        border-radius: 8px;
        font-size: 13px;
        outline: none;
    }
    .ai-widget-input-area input:focus { border-color: #5563DE; }
    .ai-widget-input-area button {
        padding: 8px 14px;
        background: #5563DE;
        color: #fff;
        border: none;
        border-radius: 8px;
        font-size: 13px;
        cursor: pointer;
    }
    .ai-widget-input-area button:disabled { background: #b0b0b0; }

    .w-msg { margin-bottom: 10px; display: flex; }
    .w-msg.user { justify-content: flex-end; }
    .w-msg.bot { justify-content: flex-start; }
    .w-bubble {
        max-width: 85%;
        padding: 8px 14px;
        border-radius: 14px;
        font-size: 13px;
        line-height: 1.5;
    }
    .w-bubble.user { background: #5563DE; color: #fff; border-bottom-right-radius: 4px; }
    .w-bubble.bot { background: #e8ecf1; color: #333; border-bottom-left-radius: 4px; }
    .w-bubble .w-book-item { padding: 6px 0; border-top: 1px solid #d0d5dd; }
    .w-bubble .w-book-item:first-of-type { border-top: none; padding-top: 0; }
    .w-book-title { font-weight: 600; }
    .w-book-title a { color: #5563DE; text-decoration: none; }
    .w-book-meta { font-size: 11px; color: #7a8494; margin-top: 1px; }
    .w-spinner { display: inline-block; width: 12px; height: 12px; border: 2px solid #ccc; border-top-color: #5563DE; border-radius: 50%; animation: w-spin 0.8s linear infinite; vertical-align: middle; margin-right: 4px; }
    @keyframes w-spin { to { transform: rotate(360deg); } }
    .w-empty { text-align: center; padding: 40px 10px; color: #999; font-size: 13px; }
</style>

<!-- 悬浮按钮 -->
<button class="ai-float-btn" id="aiFloatBtn" onclick="toggleAiWidget()" title="AI 助手">
    🤖<span class="badge-dot"></span>
</button>

<!-- 小窗 -->
<div class="ai-widget" id="aiWidget">
    <div class="ai-widget-header">
        <h4>🤖 AI 助手 · 小图</h4>
        <button class="close-btn" onclick="toggleAiWidget()">&times;</button>
    </div>
    <div class="ai-widget-body" id="aiWidgetBody">
        <div class="w-empty" id="widgetEmpty">
            <div style="font-size:32px;margin-bottom:8px;">📚</div>
            <p>搜书 · 借书 · 还书<br>直接跟我说～<br><br>
            <em style="font-size:12px;">试试说：<br>"借操作系统导论"<br>"我有哪几本书"<br>"水浒传讲了什么"</em></p>
        </div>
    </div>
    <div class="ai-widget-input-area">
        <input type="text" id="widgetInput" placeholder="搜书、借书、还书..." maxlength="200"
               onkeydown="if(event.key==='Enter') sendWidgetMsg()">
        <button id="widgetSendBtn" onclick="sendWidgetMsg()">发送</button>
    </div>
</div>

<script>
    var aiWidgetContextPath = '${pageContext.request.contextPath}';
    var widgetOpen = false;
    var widgetBody = document.getElementById('aiWidgetBody');
    var widgetInput = document.getElementById('widgetInput');
    var widgetSendBtn = document.getElementById('widgetSendBtn');
    var widgetEmpty = document.getElementById('widgetEmpty');
    var widgetMsgCounter = 0;

    function toggleAiWidget() {
        widgetOpen = !widgetOpen;
        document.getElementById('aiWidget').className = 'ai-widget' + (widgetOpen ? ' open' : '');
        if (widgetOpen) {
            widgetInput.focus();
        }
    }

    function sendWidgetMsg() {
        var message = widgetInput.value.trim();
        if (!message) return;
        if (widgetEmpty) widgetEmpty.style.display = 'none';

        appendWidgetMsg('user', message);
        widgetInput.value = '';
        widgetSendBtn.disabled = true;

        widgetMsgCounter++;
        var loaderId = 'wld' + widgetMsgCounter;
        appendWidgetMsg('bot', '<span id="' + loaderId + '"><span class="w-spinner"></span>思考中...</span>');

        $.ajax({
            url: aiWidgetContextPath + '/ai/chat',
            type: 'POST',
            data: { message: message },
            dataType: 'json',
            timeout: 35000,
            success: function (res) {
                removeWidgetLoader(loaderId);
                if (!res.success) {
                    appendWidgetMsg('bot', '<span style="color:#999;font-size:13px;">' + (res.error || '出错了') + '</span>');
                    widgetSendBtn.disabled = false;
                    return;
                }

                // intent=myLends → 查借阅后自动再调接口
                if (res.intent === 'myLends') {
                    appendWidgetMsg('bot', '<span>' + (res.reply || '') + '</span>');
                    setTimeout(function() { fetchMyLends(); }, 200);
                    widgetSendBtn.disabled = false;
                    return;
                }

                // borrow/return/tool_calling → 显示回复
                var reply = res.reply || '';
                var html = '<div style="margin-bottom:4px;">' + reply + '</div>';

                // 如果有图书列表，展示精简版
                if (res.books && res.books.length > 0) {
                    html += '<div style="border-top:1px solid #d0d5dd;padding-top:6px;margin-top:6px;">';
                    for (var i = 0; i < Math.min(res.books.length, 5); i++) {
                        var b = res.books[i];
                        html += '<div style="padding:3px 0;font-size:12px;">';
                        html += '<span style="font-weight:600;"><a href="reader_book_detail.html?bookId=' + b.bookId + '" target="_blank">' + esc(b.name) + '</a></span>';
                        html += ' <span style="color:#7a8494;">' + esc(b.author || '') + '</span>';
                        html += '</div>';
                    }
                    if (res.books.length > 5) html += '<div style="font-size:11px;color:#999;padding-top:2px;">还有 ' + (res.books.length - 5) + ' 本...</div>';
                    html += '</div>';
                }

                appendWidgetMsg('bot', html);
                widgetSendBtn.disabled = false;
            },
            error: function (xhr, status) {
                removeWidgetLoader(loaderId);
                var msg = (xhr.responseJSON && xhr.responseJSON.error) ? xhr.responseJSON.error : '请求失败';
                if (status === 'timeout') msg = '请求超时，请稍后重试';
                else if (xhr.status === 401) msg = '登录已过期，请重新登录';
                else if (xhr.status === 403) msg = '当前账号没有 AI 助手权限';
                else if (xhr.status >= 500) msg = 'AI 接口异常，请稍后再试';
                appendWidgetMsg('bot', '<span style="color:#999;font-size:13px;">' + msg + '</span>');
                widgetSendBtn.disabled = false;
            }
        });
    }

    function appendWidgetMsg(role, html) {
        var div = document.createElement('div');
        div.className = 'w-msg ' + role;
        var bubble = document.createElement('div');
        bubble.className = 'w-bubble ' + role;
        bubble.innerHTML = html;
        div.appendChild(bubble);
        widgetBody.appendChild(div);
        widgetBody.scrollTop = widgetBody.scrollHeight;
    }

    function removeWidgetLoader(id) {
        var el = document.getElementById(id);
        if (el) { var b = el.closest('.w-msg'); if (b) b.remove(); }
    }

    function esc(s) { if (!s) return ''; return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }

    function fetchMyLends() {
        widgetMsgCounter++;
        var loaderId = 'wld' + widgetMsgCounter;
        appendWidgetMsg('bot', '<span id="' + loaderId + '"><span class="w-spinner"></span>查询中...</span>');

        $.ajax({
            url: aiWidgetContextPath + '/ai/myLends', type: 'GET', dataType: 'json', timeout: 10000,
            success: function (res) {
                removeWidgetLoader(loaderId);
                if (!res.success || !res.books || res.books.length === 0) {
                    appendWidgetMsg('bot', '<span style="color:#999;font-size:13px;">你目前没有未归还的图书哦 📚</span>');
                    return;
                }
                var html = '<div style="border-top:1px solid #d0d5dd;padding-top:6px;">';
                for (var i = 0; i < res.books.length; i++) {
                    var b = res.books[i];
                    html += '<div style="padding:4px 0;font-size:12px;">';
                    html += '<span style="font-weight:600;">' + esc(b.bookName) + '</span>';
                    html += ' <span style="color:#7a8494;">' + (b.lendDate ? esc(b.lendDate.substring(0,10)) : '') + '</span>';
                    if (b.overdueDays > 0) html += ' <span style="color:#ff4d4f;">逾期' + b.overdueDays + '天</span>';
                    html += '</div>';
                }
                html += '</div>';
                appendWidgetMsg('bot', html);
            },
            error: function () { removeWidgetLoader(loaderId); }
        });
    }
</script>
