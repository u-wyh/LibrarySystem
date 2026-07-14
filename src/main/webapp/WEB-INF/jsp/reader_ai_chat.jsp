<%-- 作用：AI 阅读助手页面，支持搜书、借书、还书全语音交互。 --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>AI 阅读助手</title>
    <link rel="stylesheet" href="css/bootstrap.min.css">
    <script src="js/jquery-3.2.1.js"></script>
    <script src="js/bootstrap.min.js"></script>
    <script>
        $(function () { $('#header').load('reader_header.html'); });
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
        .btn-voice {
            width: 40px; height: 40px; border-radius: 50%; border: none;
            background: #f0f0f0; color: #555; font-size: 18px;
            cursor: pointer; transition: 0.2s; flex-shrink: 0;
            display: flex; align-items: center; justify-content: center;
        }
        .btn-voice:hover { background: #e0e0e0; border-color: #5563DE; color: #5563DE; }
        .btn-voice.listening {
            background: #ff4d4f; color: #fff;
            animation: pulse 1s infinite;
        }
        @keyframes pulse {
            0% { box-shadow: 0 0 0 0 rgba(255,77,79,0.4); }
            70% { box-shadow: 0 0 0 10px rgba(255,77,79,0); }
            100% { box-shadow: 0 0 0 0 rgba(255,77,79,0); }
        }
        .chat-actions { padding: 8px 30px 4px; display: flex; gap: 8px; }
        .chat-actions button { padding: 4px 12px; background: #f0f0f0; color: #555; border: 1px solid #d9d9d9; border-radius: 14px; font-size: 12px; cursor: pointer; transition: 0.2s; }
        .chat-actions button:hover { background: #e0e0e0; border-color: #5563DE; color: #5563DE; }
        .message-bubble { margin-bottom: 16px; display: flex; }
        .message-user { justify-content: flex-end; }
        .message-bot { justify-content: flex-start; }
        .bubble { max-width: 80%; padding: 12px 18px; border-radius: 16px; font-size: 14px; line-height: 1.6; }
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
        .btn-borrow { display: inline-block; padding: 4px 14px; background: #52c41a; color: #fff; border: none; border-radius: 4px; font-size: 12px; cursor: pointer; }
        .btn-borrow:hover { background: #389e0d; }
        .btn-borrow:disabled { background: #b0b0b0; cursor: not-allowed; }
        .btn-return { display: inline-block; padding: 4px 14px; background: #ff7a45; color: #fff; border: none; border-radius: 4px; font-size: 12px; cursor: pointer; }
        .btn-return:hover { background: #d9534f; }
        .btn-return:disabled { background: #b0b0b0; cursor: not-allowed; }
        .empty-state { text-align: center; padding: 60px 20px; color: #999; }
        .empty-state .emoji { font-size: 48px; }
        .empty-state p { font-size: 14px; margin: 0; }
        .spinner { display: inline-block; width: 16px; height: 16px; border: 2px solid #ccc; border-top-color: #5563DE; border-radius: 50%; animation: spin 0.8s linear infinite; vertical-align: middle; margin-right: 6px; }
        @keyframes spin { to { transform: rotate(360deg); } }
        .success-msg { color: #52c41a; font-weight: 600; }
        .fail-msg { color: #ff4d4f; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="chat-container">
    <div class="chat-header">
        <h3>AI 阅读助手</h3>
        <p>搜书 · 借书 · 还书 — 直接跟我说就行</p>
    </div>
    <div class="chat-actions">
        <button onclick="showMyLends()">我的借阅</button>
        <button onclick="clearChat()">清除对话</button>
    </div>
    <div class="chat-body" id="chatBody">
        <div class="empty-state" id="emptyState">
            <div class="emoji">&#x1F4DA;</div>
            <p>直接跟我说你的需求<br>
            例如：<em>"我想学习操作系统"</em><br>
            或者：<em>"借操作系统导论"</em> / <em>"还计算机网络"</em></p>
        </div>
    </div>
    <div class="chat-input-area">
        <input type="text" id="userInput" placeholder="搜书、借书、还书，直接跟我说..." maxlength="200"
               onkeydown="if(event.key==='Enter') sendMessage()">
        <button id="voiceBtn" class="btn-voice" onclick="toggleVoice()" title="语音输入">🎤</button>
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
        appendMessage('bot', '<span id="' + loaderId + '"><span class="spinner"></span>...</span>');

        $.ajax({
            url: '/ai/chat',
            type: 'POST',
            data: { message: message },
            dataType: 'json',
            timeout: 15000,
            success: function (res) {
                removeLoader(loaderId);

                // intent=borrow/return → 自动操作完成，显示结果
                if (res.intent === 'borrow' || res.intent === 'return') {
                    var reply = res.reply || (res.borrowSuccess || res.returnSuccess ? '操作成功！' : '操作失败');
                    var cls = (res.borrowSuccess || res.returnSuccess) ? 'success-msg' : 'fail-msg';
                    appendMessage('bot', '<span class="' + cls + '">' + reply + '</span>');
                    finish();
                    return;
                }

                // intent=myLends → 自动展示我的借阅
                if (res.intent === 'myLends') {
                    appendMessage('bot', '<span>' + (res.reply || '') + '</span>');
                    setTimeout(function() { showMyLends(); }, 300);
                    finish();
                    return;
                }

                // greeting → 显示问候
                if (res.intent === 'greeting') {
                    appendMessage('bot', '<span>' + (res.reply || '你好！') + '</span>');
                    finish();
                    return;
                }

                // search → 展示图书列表
                var reply = res.reply || '为你找到 ' + res.books.length + ' 本相关图书';
                var html = '<div style="margin-bottom:8px;">' + reply + '</div>';
                if (res.books.length > 0) {
                    for (var i = 0; i < res.books.length; i++) {
                        var b = res.books[i];
                        html += '<div class="book-item">';
                        html += '<div class="book-title"><a href="reader_book_detail.html?bookId=' + b.bookId + '" target="_blank">' + esc(b.name) + '</a></div>';
                        html += '<div class="book-meta">' + esc(b.author || '') + (b.className ? ' - ' + esc(b.className) : '') + '</div>';
                        if (b.reason) html += '<div class="book-reason">' + esc(b.reason) + '</div>';
                        if (b.isBorrowed) {
                            html += '<div style="margin-top:4px;"><span style="color:#999;font-size:12px;">已借出</span></div>';
                        } else {
                            html += '<div style="margin-top:4px;"><button class="btn-borrow" onclick="borrowBook(' + b.bookId + ', \'' + escAttr(b.name) + '\', this)">借阅此书</button></div>';
                        }
                        html += '</div>';
                    }
                }
                appendMessage('bot', html);
                finish();
            },
            error: function (xhr, status) {
                removeLoader(loaderId);
                var msg = '请求失败';
                if (status === 'timeout') msg = '请求超时，请稍后重试';
                else if (xhr.status === 403) msg = '无权限，请刷新页面重新登录';
                else msg = '网络请求失败 (' + xhr.status + ')';
                appendMessage('bot', '<span class="hint-text">' + msg + '</span>');
                finish();
            }
        });
    }

    function finish() {
        sendBtn.disabled = false;
        userInput.focus();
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

    function clearChat() {
        chatBody.innerHTML = '';
        chatBody.innerHTML = '<div class="empty-state" id="emptyState">'
            + '<div class="emoji">&#x1F4DA;</div>'
            + '<p>直接跟我说你的需求<br>例如：<em>"借操作系统导论"</em></p></div>';
        emptyState = document.getElementById('emptyState');
    }

    function showMyLends() {
        if (emptyState) emptyState.style.display = 'none';
        var loaderId = 'ld' + Date.now();
        appendMessage('bot', '<span id="' + loaderId + '"><span class="spinner"></span>查询中...</span>');

        $.ajax({
            url: '/ai/myLends', type: 'GET', dataType: 'json', timeout: 10000,
            success: function (res) {
                removeLoader(loaderId);
                if (!res.success) { appendMessage('bot', '<span class="hint-text">' + (res.error || '查询失败') + '</span>'); return; }
                var html = '<div style="margin-bottom:8px;">' + (res.reply || '') + '</div>';
                if (res.books && res.books.length > 0) {
                    for (var i = 0; i < res.books.length; i++) {
                        var b = res.books[i];
                        html += '<div class="book-item">';
                        html += '<div class="book-title"><a href="reader_book_detail.html?bookId=' + b.bookId + '" target="_blank">' + esc(b.bookName) + '</a></div>';
                        html += '<div class="book-meta">借阅日期: ' + esc(b.lendDate || '未知');
                        if (b.overdueDays > 0) html += ' · <span style="color:#ff4d4f;">逾期 ' + b.overdueDays + ' 天</span>';
                        html += '</div>';
                        html += '<div style="margin-top:4px;"><button class="btn-return" onclick="returnBook(' + b.bookId + ', \'' + escAttr(b.bookName) + '\', this)">归还此书</button></div>';
                        html += '</div>';
                    }
                }
                appendMessage('bot', html);
            },
            error: function () { removeLoader(loaderId); appendMessage('bot', '<span class="hint-text">查询失败</span>'); }
        });
    }

    function borrowBook(bookId, bookName, btn) {
        if (btn.disabled) return;
        btn.disabled = true; btn.textContent = '借阅中...';
        $.ajax({
            url: '/ai/borrow', type: 'POST', data: { bookId: bookId }, dataType: 'json', timeout: 10000,
            success: function (res) {
                if (res.success) { btn.textContent = '已借阅'; btn.disabled = true;
                    appendMessage('bot', '<span class="success-msg">✅ ' + esc(res.message) + '</span>'); }
                else { btn.textContent = '借阅此书'; btn.disabled = false;
                    appendMessage('bot', '<span class="fail-msg">借阅失败: ' + esc(res.error || '') + '</span>'); }
            },
            error: function () { btn.textContent = '借阅此书'; btn.disabled = false; }
        });
    }

    function returnBook(bookId, bookName, btn) {
        if (btn.disabled) return;
        btn.disabled = true; btn.textContent = '归还中...';
        $.ajax({
            url: '/ai/return', type: 'POST', data: { bookId: bookId }, dataType: 'json', timeout: 10000,
            success: function (res) {
                if (res.success) { btn.textContent = '已归还'; btn.disabled = true;
                    appendMessage('bot', '<span class="success-msg">✅ ' + esc(res.message) + '</span>'); }
                else { btn.textContent = '归还此书'; btn.disabled = false;
                    appendMessage('bot', '<span class="fail-msg">归还失败: ' + esc(res.error || '') + '</span>'); }
            },
            error: function () { btn.textContent = '归还此书'; btn.disabled = false; }
        });
    }

    function esc(s) { if (!s) return ''; return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
    function escAttr(s) { return esc(s).replace(/'/g,'&#39;'); }

    // ============================================================
    // 语音输入
    // ============================================================
    var recognition = null;
    var isListening = false;
    var voiceBtn = document.getElementById('voiceBtn');

    function toggleVoice() {
        if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
            appendMessage('bot', '<span class="hint-text">你的浏览器不支持语音识别，请使用 Chrome 浏览器 🫣</span>');
            return;
        }

        if (isListening) {
            stopVoice();
            return;
        }

        startVoice();
    }

    function startVoice() {
        var SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
        recognition = new SpeechRecognition();
        recognition.lang = 'zh-CN';
        recognition.continuous = true;
        recognition.interimResults = true;
        recognition.maxAlternatives = 1;

        isListening = true;
        voiceBtn.textContent = '🔴';
        voiceBtn.className = 'btn-voice listening';
        voiceBtn.title = '点击停止';

        var finalTranscript = '';

        recognition.onresult = function (event) {
            for (var i = event.resultIndex; i < event.results.length; i++) {
                if (event.results[i].isFinal) finalTranscript += event.results[i][0].transcript;
            }
            if (finalTranscript) userInput.value = finalTranscript;
        };

        recognition.onerror = function (event) {
            stopVoice();
            var msg = '语音识别失败';
            if (event.error === 'no-speech') msg = '没有检测到语音，请重试';
            else if (event.error === 'audio-capture') msg = '找不到麦克风，请检查权限';
            else if (event.error === 'not-allowed') msg = '麦克风权限被拒绝，请在浏览器中允许麦克风访问';
            appendMessage('bot', '<span class="hint-text">' + msg + '</span>');
        };

        recognition.onend = function () {
            if (isListening) {
                try { recognition.start(); } catch(e) {}
                return;
            }
            voiceBtn.textContent = '🎤';
            voiceBtn.className = 'btn-voice';
            voiceBtn.title = '语音输入';
            if (finalTranscript && finalTranscript.trim()) sendMessage();
        };

        try {
            recognition.start();
        } catch (e) {
            stopVoice();
            appendMessage('bot', '<span class="hint-text">启动语音识别失败：' + e.message + '</span>');
        }
    }

    function stopVoice() {
        isListening = false;
        voiceBtn.textContent = '🎤';
        voiceBtn.className = 'btn-voice';
        voiceBtn.title = '语音输入';
        if (recognition) {
            try { recognition.stop(); } catch (e) { /* ignore */ }
            recognition = null;
        }
    }
</script>
</body>
</html>
