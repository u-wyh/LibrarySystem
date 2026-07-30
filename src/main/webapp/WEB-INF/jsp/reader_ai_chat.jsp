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
        /* ---- 全局 ---- */
        body {
            background: linear-gradient(135deg, #e8ecf4 0%, #d5dce8 100%);
            margin: 0; padding-top: 70px; font-family: -apple-system, 'Segoe UI', sans-serif;
        }
        /* ---- 聊天容器 ---- */
        .chat-wrapper {
            max-width: 760px; margin: 16px auto 30px;
            background: #fff; border-radius: 20px;
            box-shadow: 0 4px 30px rgba(0,0,0,0.08);
            overflow: hidden; display: flex; flex-direction: column; height: calc(100vh - 130px);
        }
        /* ---- 头部 ---- */
        .chat-head {
            background: linear-gradient(135deg, #5563DE 0%, #74ABE2 100%);
            padding: 18px 28px; display: flex; align-items: center; gap: 14px;
            flex-shrink: 0;
        }
        .chat-avatar {
            width: 44px; height: 44px; border-radius: 50%;
            background: rgba(255,255,255,0.2);
            display: flex; align-items: center; justify-content: center;
            font-size: 24px; flex-shrink: 0;
        }
        .chat-head-info { flex:1; color:#fff; }
        .chat-head-info h3 { margin:0; font-size:18px; font-weight:600; }
        .chat-head-info p { margin:2px 0 0; font-size:13px; opacity:0.85; }
        .chat-head-actions { display:flex; gap:6px; }
        .chat-head-actions button {
            background: rgba(255,255,255,0.15); color:#fff; border:none;
            padding:6px 14px; border-radius:14px; font-size:12px; cursor:pointer;
            transition:0.2s;
        }
        .chat-head-actions button:hover { background: rgba(255,255,255,0.28); }
        /* ---- 消息区 ---- */
        .chat-body {
            flex:1; overflow-y: auto; padding: 20px 24px;
            background: #f8f9fc;
        }
        .chat-body::-webkit-scrollbar { width:4px; }
        .chat-body::-webkit-scrollbar-thumb { background:#d0d5dd; border-radius:2px; }
        /* ---- 消息气泡 ---- */
        .msg-row { display:flex; margin-bottom:14px; animation:fadeIn 0.25s ease; }
        @keyframes fadeIn { from{opacity:0;transform:translateY(8px)} to{opacity:1;transform:translateY(0)} }
        .msg-right { justify-content:flex-end; }
        .msg-left { justify-content:flex-start; }
        .msg-bubble {
            max-width:78%; padding:10px 16px; border-radius:16px;
            font-size:14px; line-height:1.6; position:relative;
        }
        .msg-bubble.user {
            background:#5563DE; color:#fff;
            border-bottom-right-radius:4px;
        }
        .msg-bubble.bot {
            background:#fff; color:#333;
            border-bottom-left-radius:4px;
            box-shadow: 0 1px 6px rgba(0,0,0,0.06);
        }
        /* ---- 思维链（AI 思考过程） ---- */
        .thought-toggle {
            display:inline-flex; align-items:center; gap:4px;
            font-size:12px; color:#8c8f9c; cursor:pointer;
            padding:3px 10px; border-radius:10px;
            background:#f0f2f6; margin-bottom:8px;
            transition:0.15s; user-select:none;
        }
        .thought-toggle:hover { background:#e4e7ee; color:#5563DE; }
        .thought-toggle .arrow { transition:transform 0.2s; display:inline-block; }
        .thought-toggle .arrow.open { transform:rotate(90deg); }
        .thought-chain { display:none; margin-bottom:10px; }
        .thought-chain.open { display:block; }
        .thought-step {
            padding:8px 12px; margin-bottom:6px;
            border-left:3px solid #d0d5dd;
            border-radius:0 6px 6px 0;
            background:#f8f9fc; font-size:13px; line-height:1.5;
        }
        .thought-step.thought { border-left-color:#5563DE; }
        .thought-step.action { border-left-color:#52c41a; }
        .thought-step.observation { border-left-color:#fa8c16; }
        .thought-step.final { border-left-color:#ff4d4f; }
        .thought-step .step-label {
            font-size:11px; font-weight:600; text-transform:uppercase;
            letter-spacing:0.5px; margin-bottom:4px;
        }
        .thought-step .step-label.thought-label { color:#5563DE; }
        .thought-step .step-label.action-label { color:#52c41a; }
        .thought-step .step-label.observation-label { color:#fa8c16; }
        .thought-step .step-label.final-label { color:#ff4d4f; }
        .thought-step .step-text { color:#333; word-break:break-word; }
        .thought-step .step-mono {
            font-family:'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace;
            font-size:12px; color:#666; background:#f0f2f6;
            padding:2px 6px; border-radius:4px; word-break:break-all;
        }
        .msg-bubble.bot .hint-text { color:#999; font-size:13px; }
        .msg-bubble .book-item {
            padding:8px 0; border-top:1px solid #eef0f4;
        }
        .msg-bubble .book-item:first-of-type { border-top:none; padding-top:0; }
        .msg-bubble .book-name { font-weight:600; color:#2c3e50; }
        .msg-bubble .book-name a { color:#5563DE; text-decoration:none; }
        .msg-bubble .book-name a:hover { text-decoration:underline; }
        .msg-bubble .book-meta { font-size:12px; color:#8c8f9c; margin-top:1px; }
        .msg-bubble .book-reason { font-size:12px; color:#52c41a; margin-top:2px; }
        .msg-bubble .btn-sm {
            display:inline-block; padding:3px 14px; border:none; border-radius:6px;
            font-size:12px; cursor:pointer; margin-top:4px; transition:0.15s;
        }
        .btn-borrow { background:#52c41a; color:#fff; }
        .btn-borrow:hover { background:#389e0d; }
        .btn-borrow:disabled { background:#b0b0b0; cursor:not-allowed; }
        .btn-return { background:#ff7a45; color:#fff; }
        .btn-return:hover { background:#d9534f; }
        .btn-return:disabled { background:#b0b0b0; cursor:not-allowed; }
        .suc { color:#52c41a; font-weight:600; }
        .err { color:#ff4d4f; }
        /* 打字指示器 */
        .typing-dots { display:inline-flex; align-items:center; gap:3px; padding:5px 0; }
        .typing-dots span {
            width:6px; height:6px; border-radius:50%; background:#8c8f9c;
            animation:dotPulse 1.2s infinite ease-in-out;
        }
        .typing-dots span:nth-child(2) { animation-delay:0.2s; }
        .typing-dots span:nth-child(3) { animation-delay:0.4s; }
        @keyframes dotPulse {
            0%,60%,100% { transform:scale(0.6); opacity:0.4; }
            30% { transform:scale(1); opacity:1; }
        }
        /* ---- 快捷建议 ---- */
        .suggest-bar {
            padding:6px 24px; display:flex; gap:6px; flex-wrap:wrap;
            background:#f8f9fc; border-top:1px solid #eef0f4; flex-shrink:0;
        }
        .suggest-bar button {
            padding:4px 12px; background:#eef0f4; color:#555;
            border:none; border-radius:12px; font-size:12px; cursor:pointer;
            transition:0.15s;
        }
        .suggest-bar button:hover { background:#dde0e8; color:#5563DE; }
        /* ---- 输入区 ---- */
        .chat-input {
            padding:12px 20px 16px; background:#fff;
            border-top:1px solid #eef0f4; display:flex; gap:8px;
            align-items:center; flex-shrink:0;
        }
        .chat-input input {
            flex:1; padding:10px 16px; border:1px solid #e0e2e8;
            border-radius:24px; font-size:14px; outline:none;
            transition:0.2s; background:#f5f6fa;
        }
        .chat-input input:focus { border-color:#5563DE; background:#fff; box-shadow:0 0 0 3px rgba(85,99,222,0.12); }
        .chat-input .voice-btn {
            width:40px; height:40px; border-radius:50%; border:1px solid #e0e2e8;
            background:#f5f6fa; font-size:18px; cursor:pointer; transition:0.2s;
            display:flex; align-items:center; justify-content:center; flex-shrink:0;
        }
        .chat-input .voice-btn:hover { border-color:#5563DE; color:#5563DE; }
        .chat-input .voice-btn.listening {
            background:#ff4d4f; color:#fff; border-color:#ff4d4f;
            animation:pulse 1s infinite;
        }
        @keyframes pulse {
            0% { box-shadow:0 0 0 0 rgba(255,77,79,0.4); }
            70% { box-shadow:0 0 0 10px rgba(255,77,79,0); }
            100% { box-shadow:0 0 0 0 rgba(255,77,79,0); }
        }
        .chat-input .send-btn {
            padding:10px 22px; background:#5563DE; color:#fff;
            border:none; border-radius:24px; font-size:14px; cursor:pointer;
            transition:0.2s; font-weight:500; flex-shrink:0;
        }
        .chat-input .send-btn:hover { background:#4452c9; }
        .chat-input .send-btn:disabled { background:#b0b0b0; cursor:not-allowed; }
        /* ---- 空状态 ---- */
        .empty-state {
            display:flex; flex-direction:column; align-items:center; justify-content:center;
            height:100%; color:#999; text-align:center; padding:20px;
        }
        .empty-state .big-icon { font-size:56px; margin-bottom:8px; }
        .empty-state p { font-size:14px; margin:4px 0; line-height:1.6; }
        .empty-state em { font-style:normal; color:#5563DE; }
    </style>
</head>
<body>
<div id="header"></div>
<div class="chat-wrapper">
    <!-- 头部 -->
    <div class="chat-head">
        <div class="chat-avatar">🤖</div>
        <div class="chat-head-info">
            <h3>小图 · AI 阅读助手</h3>
            <p>搜书 · 借书 · 还书 · 荐购 · 收藏，直接说就行</p>
        </div>
        <div class="chat-head-actions">
            <button onclick="showMyLends()">📖 我的借阅</button>
            <button onclick="clearChat()">🗑 清除</button>
        </div>
    </div>
    <!-- 消息区 -->
    <div class="chat-body" id="chatBody">
        <div class="empty-state" id="emptyState">
            <div class="big-icon">📚</div>
            <p>跟我说你的需求，例如：<br>
            <em>「推荐几本书」</em> · <em>「借操作系统导论」</em><br>
            <em>「建议购买数据库系统概念」</em> · <em>「我收藏了哪些书」</em></p>
        </div>
    </div>
    <!-- 快捷建议 -->
    <div class="suggest-bar">
        <button onclick="quickSend('推荐几本书')">🔥 推荐</button>
        <button onclick="quickSend('我的借阅')">📖 借阅</button>
        <button onclick="quickSend('我的收藏')">❤️ 收藏</button>
        <button onclick="quickSend('建议购买数据库系统概念')">📋 荐购</button>
    </div>
    <!-- 输入区 -->
    <div class="chat-input">
        <button id="voiceBtn" class="voice-btn" onclick="toggleVoice()" title="语音输入">🎤</button>
        <input type="text" id="userInput" placeholder="搜书、借书、还书，直接跟我说…" maxlength="200"
               onkeydown="if(event.key==='Enter') sendMessage()">
        <button id="sendBtn" class="send-btn" onclick="sendMessage()">发送</button>
    </div>
</div>

<script>
var ctx = '${pageContext.request.contextPath}';
var chatBody = document.getElementById('chatBody');
var userInput = document.getElementById('userInput');
var sendBtn = document.getElementById('sendBtn');
var emptyState = document.getElementById('emptyState');

function sendMessage() {
    var message = userInput.value.trim();
    if (!message) return;
    if (emptyState) emptyState.style.display = 'none';
    appendMsg('user', esc(message));
    userInput.value = '';
    sendBtn.disabled = true;
    var loaderId = 'ld' + Date.now();
    appendMsg('bot', '<div class="typing-dots" id="' + loaderId + '"><span></span><span></span><span></span></div>');
    $.ajax({
        url: ctx + '/ai/chat', type: 'POST', data: { message: message }, dataType: 'json', timeout: 35000,
        success: function (res) {
            removeLoader(loaderId);
            if (res.intent === 'myLends') {
                appendMsg('bot', '<span>' + (res.reply || '') + '</span>');
                setTimeout(function() { showMyLends(); }, 200);
                finish(); return;
            }
            if (res.intent === 'greeting') {
                appendMsg('bot', '<span>' + (res.reply || '你好！') + '</span>');
                finish(); return;
            }
            var reply = res.reply || '为你找到 ' + (res.books ? res.books.length : 0) + ' 本相关图书';
            var html = '';

            // 思维链（AI 思考过程）
            if (res.thoughts && res.thoughts.length > 0) {
                html += '<div class="thought-toggle" onclick="toggleThought(this)">'
                    + '🧠 小图的思考过程 <span class="arrow">▸</span>'
                    + '</div>';
                html += '<div class="thought-chain">';
                for (var t = 0; t < res.thoughts.length; t++) {
                    var st = res.thoughts[t];
                    // 无工具调用时，thought 即是 final 回答中的推理部分
                    if (st.isFinal && !st.action && res.thoughts.length === 1) {
                        // 单一步骤：把 thought 当推理显示
                        html += '<div class="thought-step thought">'
                            + '<div class="step-label thought-label">💭 推理</div>'
                            + '<div class="step-text">' + esc(st.thought) + '</div></div>';
                    } else if (st.thought && !st.isFinal) {
                        html += '<div class="thought-step thought">'
                            + '<div class="step-label thought-label">💭 推理（第' + (st.round+1) + '步）</div>'
                            + '<div class="step-text">' + esc(st.thought) + '</div></div>';
                    }
                    if (st.action) {
                        html += '<div class="thought-step action">'
                            + '<div class="step-label action-label">🔧 行动：' + esc(st.action) + '</div>'
                            + '<div class="step-mono">' + esc(st.actionArgs || '') + '</div></div>';
                    }
                    if (st.observation) {
                        html += '<div class="thought-step observation">'
                            + '<div class="step-label observation-label">📊 观察结果</div>'
                            + '<div class="step-text">' + esc(st.observation) + '</div></div>';
                    }
                    if (st.isFinal) {
                        html += '<div class="thought-step final">'
                            + '<div class="step-label final-label">✅ 最终回答</div>'
                            + '<div class="step-text">' + esc(st.thought) + '</div></div>';
                    }
                }
                html += '</div>';
            }

            html += '<div style="margin-bottom:6px;">' + reply + '</div>';
            if (res.books && res.books.length > 0) {
                for (var i = 0; i < res.books.length; i++) {
                    var b = res.books[i];
                    html += '<div class="book-item">';
                    html += '<div class="book-name"><a href="reader_book_detail.html?bookId=' + b.bookId + '" target="_blank">' + esc(b.name || b.bookName || '') + '</a></div>';
                    html += '<div class="book-meta">' + esc(b.author || '') + (b.className ? ' · ' + esc(b.className) : '') + '</div>';
                    if (b.reason) html += '<div class="book-reason">' + esc(b.reason) + '</div>';
                    if (b.isBorrowed === false && b.bookId) {
                        html += '<div><button class="btn-sm btn-borrow" onclick="borrowBook(' + b.bookId + ', \'' + escAttr(b.name) + '\', this)">借阅此书</button></div>';
                    } else if (b.isBorrowed) {
                        html += '<div><span style="color:#999;font-size:12px;">已借出</span></div>';
                    }
                    html += '</div>';
                }
            }
            appendMsg('bot', html);
            finish();
        },
        error: function (xhr, status) {
            removeLoader(loaderId);
            var msg = (xhr.responseJSON && xhr.responseJSON.error) ? xhr.responseJSON.error : '请求失败';
            if (status === 'timeout') msg = '⏱ 请求超时，请稍后重试';
            else if (xhr.status === 401) msg = '登录已过期，请重新登录';
            else if (xhr.status === 403) msg = '🚫 当前账号没有 AI 助手权限';
            else if (xhr.status >= 500) msg = 'AI 接口异常，请稍后再试';
            else msg = '网络请求失败 (' + xhr.status + ')';
            appendMsg('bot', '<span class="hint-text">' + msg + '</span>');
            finish();
        }
    });
}

function finish() { sendBtn.disabled = false; userInput.focus(); }

function quickSend(text) {
    userInput.value = text;
    sendMessage();
}

function appendMsg(role, html) {
    var row = document.createElement('div');
    row.className = 'msg-row ' + (role === 'user' ? 'msg-right' : 'msg-left');
    var bubble = document.createElement('div');
    bubble.className = 'msg-bubble ' + role;
    bubble.innerHTML = html;
    row.appendChild(bubble);
    chatBody.appendChild(row);
    chatBody.scrollTop = chatBody.scrollHeight;
}

function toggleThought(el) {
    var chain = el.nextElementSibling;
    var arrow = el.querySelector('.arrow');
    if (chain && chain.classList.contains('thought-chain')) {
        chain.classList.toggle('open');
        arrow.classList.toggle('open');
    }
}

function removeLoader(id) {
    var el = document.getElementById(id);
    if (el) { var b = el.closest('.msg-row'); if (b) b.remove(); }
}

function clearChat() {
    $.ajax({ url: ctx + '/ai/clearMemory', method: 'POST' });
    chatBody.innerHTML = '<div class="empty-state" id="emptyState">'
        + '<div class="big-icon">📚</div>'
        + '<p>跟我说你的需求，例如：<br>'
        + '<em>「推荐几本书」</em> · <em>「借操作系统导论」</em></p></div>';
    emptyState = document.getElementById('emptyState');
}

function showMyLends() {
    if (emptyState) emptyState.style.display = 'none';
    var loaderId = 'ld' + Date.now();
    appendMsg('bot', '<div class="typing-dots" id="' + loaderId + '"><span></span><span></span><span></span></div>');
    $.ajax({
        url: ctx + '/ai/myLends', type: 'GET', dataType: 'json', timeout: 10000,
        success: function (res) {
            removeLoader(loaderId);
            if (!res.success) { appendMsg('bot', '<span class="hint-text">' + (res.error || '查询失败') + '</span>'); return; }
            var html = '<div style="margin-bottom:6px;">' + (res.reply || '') + '</div>';
            if (res.books && res.books.length > 0) {
                for (var i = 0; i < res.books.length; i++) {
                    var b = res.books[i];
                    html += '<div class="book-item">';
                    html += '<div class="book-name">' + esc(b.bookName || '') + '</div>';
                    html += '<div class="book-meta">借阅: ' + esc((b.lendDate || '').substring(0,10));
                    if (b.overdueDays > 0) html += ' · <span style="color:#ff4d4f;">逾期 ' + b.overdueDays + ' 天</span>';
                    html += '</div><div style="margin-top:4px;"><button class="btn-sm btn-return" onclick="returnBook(' + b.bookId + ', \'' + escAttr(b.bookName) + '\', this)">归还此书</button></div>';
                    html += '</div>';
                }
            }
            appendMsg('bot', html);
        },
        error: function (xhr) {
            removeLoader(loaderId);
            appendMsg('bot', '<span class="hint-text">' + ((xhr.responseJSON && xhr.responseJSON.error) || '查询失败') + '</span>');
        }
    });
}

function borrowBook(bookId, bookName, btn) {
    if (btn.disabled) return;
    btn.disabled = true; btn.textContent = '借阅中…';
    $.ajax({
        url: ctx + '/ai/borrow', type: 'POST', data: { bookId: bookId }, dataType: 'json', timeout: 10000,
        success: function (res) {
            if (res.success) { btn.textContent = '已借阅'; btn.disabled = true;
                appendMsg('bot', '<span class="suc">✅ ' + esc(res.message) + '</span>'); }
            else { btn.textContent = '借阅此书'; btn.disabled = false;
                appendMsg('bot', '<span class="err">借阅失败: ' + esc(res.error || '') + '</span>'); }
        },
        error: function () { btn.textContent = '借阅此书'; btn.disabled = false; }
    });
}

function returnBook(bookId, bookName, btn) {
    if (btn.disabled) return;
    btn.disabled = true; btn.textContent = '归还中…';
    $.ajax({
        url: ctx + '/ai/return', type: 'POST', data: { bookId: bookId }, dataType: 'json', timeout: 10000,
        success: function (res) {
            if (res.success) { btn.textContent = '已归还'; btn.disabled = true;
                appendMsg('bot', '<span class="suc">✅ ' + esc(res.message) + '</span>'); }
            else { btn.textContent = '归还此书'; btn.disabled = false;
                appendMsg('bot', '<span class="err">归还失败: ' + esc(res.error || '') + '</span>'); }
        },
        error: function () { btn.textContent = '归还此书'; btn.disabled = false; }
    });
}

function esc(s) { if (!s) return ''; return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function escAttr(s) { return esc(s).replace(/'/g,'&#39;'); }

// ========== 语音输入 ==========
var recognition = null;
var isListening = false;
var voiceBtn = document.getElementById('voiceBtn');
var voiceAccum = '';

function toggleVoice() {
    if (!window.isSecureContext) {
        appendMsg('bot', '<span class="hint-text">当前页面不是 HTTPS，浏览器会禁止语音识别。请使用 HTTPS 域名访问，或先使用文字输入。</span>');
        return;
    }
    if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
        appendMsg('bot', '<span class="hint-text">当前浏览器不支持语音识别，请使用 Chrome 或 Edge 浏览器。</span>'); return;
    }
    if (recognition) {
        var txt = userInput.value.trim();
        isListening = false;
        try { recognition.stop(); } catch(e) {}
        recognition = null;
        voiceBtn.textContent = '🎤';
        voiceBtn.className = 'voice-btn';
        voiceBtn.title = '语音输入';
        if (txt) { sendMessage(); }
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
    isListening = true; voiceAccum = '';
    voiceBtn.textContent = '🔴';
    voiceBtn.className = 'voice-btn listening';
    voiceBtn.title = '点击停止';
    recognition.onresult = function (event) {
        for (var i = event.resultIndex; i < event.results.length; i++) {
            if (event.results[i].isFinal) voiceAccum += event.results[i][0].transcript;
        }
        if (voiceAccum) userInput.value = voiceAccum;
    };
    recognition.onend = function () {
        if (isListening) { try { recognition.start(); } catch(e) {} return; }
        voiceBtn.textContent = '🎤'; voiceBtn.className = 'voice-btn'; voiceBtn.title = '语音输入';
        recognition = null;
        if (voiceAccum.trim()) { userInput.value = voiceAccum; sendMessage(); }
    };
    recognition.onerror = function (event) {
        voiceBtn.textContent = '🎤'; voiceBtn.className = 'voice-btn'; voiceBtn.title = '语音输入';
        recognition = null; isListening = false;
        var reason = event && event.error ? event.error : '';
        var tip = '语音识别启动失败，请检查麦克风权限。';
        if (reason === 'not-allowed' || reason === 'service-not-allowed') {
            tip = '浏览器没有麦克风权限，或当前页面不是 HTTPS。请允许麦克风权限后重试。';
        } else if (reason === 'no-speech') {
            tip = '没有识别到语音，请靠近麦克风后重试。';
        } else if (reason === 'network') {
            tip = '语音识别服务连接失败，请检查浏览器网络或改用文字输入。';
        }
        appendMsg('bot', '<span class="hint-text">' + tip + '</span>');
    };
    try {
        recognition.start();
    } catch (e) {
        voiceBtn.textContent = '🎤'; recognition = null; isListening = false;
        appendMsg('bot', '<span class="hint-text">语音识别无法启动，请确认使用 HTTPS 页面并允许麦克风权限。</span>');
    }
}
</script>
</body>
</html>
