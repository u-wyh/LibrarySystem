<%-- 作用：AI 阅读助手页面，读者输入自然语言需求，AI 推荐图书。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>AI 阅读助手</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () {
            $('#header').load('reader_header.html');
        });
    </script>
    <style>
        body { background: linear-gradient(135deg, #74ABE2 0%, #5563DE 100%); background-attachment: fixed; margin: 0; padding-top: 80px; }
        .chat-container { max-width: 800px; margin: 30px auto; background: rgba(255,255,255,0.95); border-radius: 16px; box-shadow: 0 8px 32px rgba(0,0,0,0.12); overflow: hidden; }
        .chat-header { background: linear-gradient(135deg, #5563DE 0%, #74ABE2 100%); color: #fff; padding: 24px 30px; text-align: center; }
        .chat-header h3 { margin: 0; font-size: 22px; }
        .chat-header p { margin: 6px 0 0; opacity: 0.9; font-size: 14px; }
        .chat-body { padding: 20px 30px; min-height: 300px; max-height: 500px; overflow-y: auto; }
        .chat-input-area { padding: 16px 30px; border-top: 1px solid #e8e8e8; background: #fafafa; display: flex; gap: 10px; }
        .chat-input-area input { flex: 1; padding: 10px 16px; border: 1px solid #d9d9d9; border-radius: 8px; font-size: 14px; outline: none; }
        .chat-input-area input:focus { border-color: #5563DE; box-shadow: 0 0 0 2px rgba(85,99,222,0.2); }
        .chat-input-area button { padding: 10px 24px; background: #5563DE; color: #fff; border: none; border-radius: 8px; font-size: 14px; cursor: pointer; transition: 0.2s; }
        .chat-input-area button:hover { background: #4452c9; }
        .chat-input-area button:disabled { background: #b0b0b0; cursor: not-allowed; }
        .message-bubble { margin-bottom: 16px; display: flex; }
        .message-user { justify-content: flex-end; }
        .message-bot { justify-content: flex-start; }
        .bubble { max-width: 75%; padding: 12px 18px; border-radius: 16px; font-size: 14px; line-height: 1.6; }
        .bubble-user { background: #5563DE; color: #fff; border-bottom-right-radius: 4px; }
        .bubble-bot { background: #f0f0f0; color: #333; border-bottom-left-radius: 4px; }
        .bubble-bot .book-item { padding: 10px 0; border-top: 1px solid #e0e0e0; }
        .bubble-bot .book-item:first-of-type { border-top: none; padding-top: 0; }
        .bubble-bot .book-title { font-weight: 600; color: #2c3e50; }
        .bubble-bot .book-title a { color: #5563DE; text-decoration: none; }
        .bubble-bot .book-title a:hover { text-decoration: underline; }
        .bubble-bot .book-meta { font-size: 12px; color: #7a8494; margin-top: 2px; }
        .bubble-bot .book-reason { font-size: 12px; color: #52c41a; margin-top: 2px; }
        .bubble-bot .hint-text { color: #999; font-size: 13px; }
        .empty-state { text-align: center; padding: 60px 20px; color: #999; }
        .empty-state .emoji { font-size: 48px; margin-bottom: 12px; }
        .empty-state p { font-size: 14px; margin: 0; }
        .spinner { display: inline-block; width: 16px; height: 16px; border: 2px solid #ccc; border-top-color: #5563DE; border-radius: 50%; animation: spin 0.8s linear infinite; vertical-align: middle; margin-right: 6px; }
        @keyframes spin { to { transform: rotate(360deg); } }
    </style>
</head>
<body>
<div id="header"></div>

<div class="chat-container">
    <div class="chat-header">
        <h3>AI 阅读助手</h3>
        <p>告诉我你想学什么，我帮你找书</p>
    </div>
    <div class="chat-body" id="chatBody">
        <div class="empty-state" id="emptyState">
            <div class="emoji">&#x1F4DA;</div>
            <p>输入你的学习需求或阅读兴趣<br>例如：<em>"我想学习操作系统"</em></p>
        </div>
    </div>
    <div class="chat-input-area">
        <input type="text" id="userInput" placeholder="输入你的阅读需求..." maxlength="200"
               onkeydown="if(event.key==='Enter') sendMessage()">
        <button id="sendBtn" onclick="sendMessage()">发送</button>
    </div>
</div>

<script>
    var chatBody = document.getElementById('chatBody');
    var userInput = document.getElementById('userInput');
    var sendBtn = document.getElementById('sendBtn');
    var emptyState = document.getElementById('emptyState');

    function sendMessage() {
        var message = userInput.value.trim();
        if (!message) return;
        if (emptyState) emptyState.style.display = 'none';

        appendMessage('user', message);
        userInput.value = '';
        sendBtn.disabled = true;

        var loaderId = 'ld' + Date.now();
        appendMessage('bot', '<span id="' + loaderId + '"><span class="spinner"></span>查找中...</span>');

        $.ajax({
            url: '/ai/chat',
            type: 'POST',
            data: { message: message },
            dataType: 'json',
            timeout: 15000,
            success: function (res) {
                removeLoader(loaderId);
                if (res.success) {
                    var html = '<div style="margin-bottom:4px;"><strong>为您找到 ' + res.books.length + ' 本相关图书</strong></div>';
                    if (res.books.length === 0) {
                        html += '<div class="hint-text">' + (res.hint || '暂未找到匹配的图书') + '</div>';
                    } else {
                        for (var i = 0; i < res.books.length; i++) {
                            var b = res.books[i];
                            html += '<div class="book-item">';
                            html += '<div class="book-title"><a href="reader_book_detail.html?bookId=' + b.bookId + '" target="_blank">' + esc(b.name) + '</a></div>';
                            html += '<div class="book-meta">' + esc(b.author || '') + (b.className ? ' - ' + esc(b.className) : '') + '</div>';
                            if (b.reason) html += '<div class="book-reason">' + esc(b.reason) + '</div>';
                            html += '</div>';
                        }
                    }
                    appendMessage('bot', html);
                } else {
                    appendMessage('bot', '<span class="hint-text">' + (res.error || '出错了') + '</span>');
                }
            },
            error: function (xhr, status) {
                removeLoader(loaderId);
                var msg = '请求失败';
                if (status === 'timeout') msg = '请求超时，请稍后重试';
                else if (xhr.status === 403) msg = '无权限，请重新登录';
                else msg = '网络请求失败 (' + xhr.status + ')';
                appendMessage('bot', '<span class="hint-text">' + msg + '</span>');
            },
            complete: function () {
                sendBtn.disabled = false;
                userInput.focus();
            }
        });
    }

    function appendMessage(role, html) {
        var div = document.createElement('div');
        div.className = 'message-bubble ' + (role === 'user' ? 'message-user' : 'message-bot');
        var bubble = document.createElement('div');
        bubble.className = 'bubble ' + (role === 'user' ? 'bubble-user' : 'bubble-bot');
        bubble.innerHTML = html;
        div.appendChild(bubble);
        chatBody.appendChild(div);
        chatBody.scrollTop = chatBody.scrollHeight;
    }

    function removeLoader(id) {
        var el = document.getElementById(id);
        if (el) { var b = el.closest('.message-bubble'); if (b) b.remove(); }
    }

    function esc(s) { if (!s) return ''; return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
</script>
</body>
</html>
