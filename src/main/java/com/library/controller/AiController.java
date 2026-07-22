/**
 * 作用：AI 功能控制器。基于 LLM Tool Calling 实现智能对话。
 *      LLM 自主决策调用 searchBooks / borrowBook / returnBook / listMyBorrowedBooks 工具，
 *      后端执行后将结果送回 LLM，由 LLM 生成自然语言回复。
 */
package com.library.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.bean.Book;
import com.library.bean.Favorite;
import com.library.bean.Lend;
import com.library.bean.ReaderCard;
import com.library.service.AiService;
import com.library.service.BookService;
import com.library.service.EmbeddingService;
import com.library.service.FavoriteService;
import com.library.service.LendService;
import com.library.service.PurchaseService;
import com.library.service.RecommendationService;
import com.library.util.AiClientUtil;
import com.library.util.WebSearchUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpSession;
import java.util.*;

@Controller
public class AiController {

    @Autowired
    private AiService aiService;
    @Autowired
    private EmbeddingService embeddingService;
    @Autowired
    private BookService bookService;
    @Autowired
    private LendService lendService;
    @Autowired
    private FavoriteService favoriteService;
    @Autowired
    private PurchaseService purchaseService;
    @Autowired
    private WebSearchUtil webSearchUtil;
    @Autowired
    private RecommendationService recommendationService;
    @Autowired
    private AiClientUtil aiClient;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @RequestMapping("/chat.html")
    public ModelAndView chatPage(HttpSession session) {
        if (session.getAttribute("readercard") == null && session.getAttribute("admin") == null) {
            return new ModelAndView("redirect:/login.html");
        }
        return new ModelAndView("reader_ai_chat");
    }

    // ============================================================
    // Tool Calling 对话入口
    // ============================================================

    @RequestMapping(value = "/ai/chat", method = {RequestMethod.POST, RequestMethod.GET})
    @ResponseBody
    public Map<String, Object> chat(@RequestParam("message") String message, HttpSession session) {
        if (message == null || message.trim().isEmpty()) return error("请输入你的阅读需求");

        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) return error("请先登录");

        long readerId = readerCard.getReaderId();
        String readerName = readerCard.getName();

        if (shouldUseFastLibraryMode(message)) {
            return fallbackChat(message, readerId, readerName);
        }

        // 没有 API Key → 降级到规则模式
        if (!aiClient.isConfigured()) return fallbackChat(message, readerId, readerName);
        try {
            return toolCallingChat(message, readerId, readerName);
        } catch (Exception e) {
            Map<String, Object> err = error("AI 对话出错了: " + e.getMessage());
            err.put("reply", "抱歉，我遇到了一点小问题，请稍后再试 😅");
            return err;
        }
    }

    private Map<String, Object> toolCallingChat(String userMessage, long readerId, String readerName) throws Exception {
        String systemPrompt = aiService.getSystemPrompt(readerName);
        List<Map<String, Object>> tools = aiService.getTools();
        List<Map<String, Object>> messages = new ArrayList<>();
        messages.add(msg("user", userMessage));

        for (int round = 0; round < 5; round++) {
            AiClientUtil.LmResponse lmResp = aiClient.chatWithTools(systemPrompt, messages, tools);
            if (lmResp == null) return fallbackChat(userMessage, readerId, readerName);

            // assistant 消息
            Map<String, Object> assistantMsg = new LinkedHashMap<>();
            assistantMsg.put("role", "assistant");
            assistantMsg.put("content", lmResp.content != null ? lmResp.content : "");
            if (lmResp.hasToolCalls()) {
                assistantMsg.put("tool_calls", toToolCallMessages(lmResp.toolCalls));
            }
            messages.add(assistantMsg);

            if (!lmResp.hasToolCalls()) {
                List<Map<String, Object>> books = extractBooksFromMessages(messages);
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("message", userMessage);
                result.put("reply", lmResp.content != null ? lmResp.content : "好的，已为你处理～");
                result.put("books", books);
                result.put("intent", "tool_calling");
                return result;
            }

            for (AiClientUtil.ToolCall tc : lmResp.toolCalls) {
                String toolResult = executeTool(tc.name, tc.arguments, readerId);
                Map<String, Object> toolMsg = new LinkedHashMap<>();
                toolMsg.put("role", "tool");
                toolMsg.put("tool_call_id", tc.id);
                toolMsg.put("content", toolResult);
                messages.add(toolMsg);
            }
        }
        return fallbackChat(userMessage, readerId, readerName);
    }

    private String executeTool(String toolName, String argsJson, long readerId) throws Exception {
        switch (toolName) {
            case "searchBooks": {
                Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
                String query = args.getOrDefault("query", "");
                List<Map<String, Object>> books = embeddingService.searchByVector(query, 10);
                if (books.isEmpty()) {
                    books = localSemanticSearch(query, 10);
                }
                Map<String, Object> resp = new HashMap<>();
                resp.put("success", true);
                resp.put("books", books);
                resp.put("total", books.size());
                return objectMapper.writeValueAsString(resp);
            }
            case "borrowBook": {
                Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
                String bookName = args.getOrDefault("bookName", "");
                Book book = findBookByName(bookName);
                if (book == null) return "{\"success\": false, \"error\": \"没有找到《" + bookName + "》\"}";
                try {
                    lendService.lendBook(book.getBookId(), readerId);
                    return "{\"success\": true, \"bookName\": \"" + book.getName() + "\", \"message\": \"借阅成功\"}";
                } catch (IllegalStateException e) {
                    return "{\"success\": false, \"error\": \"" + e.getMessage().replace("\"", "'") + "\"}";
                }
            }
            case "returnBook": {
                Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
                String bookName = args.getOrDefault("bookName", "");
                Book book = findBookByName(bookName);
                if (book == null) return "{\"success\": false, \"error\": \"没有找到《" + bookName + "》\"}";
                try {
                    if (lendService.returnBook(book.getBookId(), readerId)) {
                        return "{\"success\": true, \"bookName\": \"" + book.getName() + "\"}";
                    }
                    return "{\"success\": false, \"error\": \"该书不在你的借阅中\"}";
                } catch (Exception e) {
                    return "{\"success\": false, \"error\": \"" + e.getMessage().replace("\"", "'") + "\"}";
                }
            }
            case "listMyBorrowedBooks": {
                ArrayList<Lend> lends = lendService.myLendList(readerId);
                List<Map<String, Object>> activeList = new ArrayList<>();
                for (Lend lend : lends) {
                    if (lend.getBackDate() == null) {
                        Map<String, Object> item = new HashMap<>();
                        item.put("bookName", lend.getBookName());
                        item.put("lendDate", lend.getLendDate() != null ? lend.getLendDate().toString() : "");
                        activeList.add(item);
                    }
                }
                Map<String, Object> resp = new HashMap<>();
                resp.put("success", true);
                resp.put("books", activeList);
                resp.put("total", activeList.size());
                return objectMapper.writeValueAsString(resp);
            }
            case "searchWeb": {
                Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
                String query = args.getOrDefault("query", "");
                if (query.isEmpty()) return "{\"success\": false, \"error\": \"搜索词不能为空\"}";
                String result = webSearchUtil.searchBook(query);
                return result != null ? result : "{\"success\": false, \"error\": \"未找到相关图书信息\"}";
            }
            case "fetchWebPage": {
                Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
                String url = args.getOrDefault("url", "");
                if (url.isEmpty()) return "{\"success\": false, \"error\": \"URL 不能为空\"}";
                String result = webSearchUtil.fetchUrl(url);
                return result != null ? result : "{\"success\": false, \"error\": \"获取页面内容失败\"}";
            }
            case "addFavorite": {
                Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
                String bookName = args.getOrDefault("bookName", "");
                Book book = findBookByName(bookName);
                if (book == null) return "{\"success\": false, \"error\": \"没有找到《" + bookName + "》\"}";
                favoriteService.setFavorite(readerId, book.getBookId(), true);
                boolean isFav = favoriteService.isFavorite(readerId, book.getBookId());
                Map<String, Object> favResp = new HashMap<>();
                favResp.put("success", isFav);
                favResp.put("bookName", book.getName());
                favResp.put("message", isFav ? "收藏成功" : "收藏失败");
                return objectMapper.writeValueAsString(favResp);
            }
            case "listMyFavorites": {
                List<Favorite> favorites = favoriteService.listByReader(readerId);
                List<Map<String, Object>> favList = new ArrayList<>();
                for (Favorite f : favorites) {
                    Map<String, Object> item = new HashMap<>();
                    item.put("bookName", f.getBookName());
                    item.put("author", f.getAuthor());
                    item.put("publish", f.getPublish());
                    item.put("createTime", f.getCreateTime() != null ? f.getCreateTime().toString() : "");
                    favList.add(item);
                }
                Map<String, Object> favResp = new HashMap<>();
                favResp.put("success", true);
                favResp.put("books", favList);
                favResp.put("total", favList.size());
                return objectMapper.writeValueAsString(favResp);
            }
            case "recommendBooks": {
                List<Map<String, Object>> recs = recommendationService.getPersonalized(readerId, 8);
                Map<String, Object> recResp = new HashMap<>();
                recResp.put("success", true);
                recResp.put("books", recs);
                recResp.put("total", recs.size());
                recResp.put("message", recs.isEmpty()
                        ? "暂时没有足够的借阅数据来生成个性化推荐，试试多借几本书吧 📚"
                        : "根据你的借阅和收藏记录，为你推荐以下图书 👇");
                return objectMapper.writeValueAsString(recResp);
            }
            case "suggestPurchase": {
                Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
                String bookName = args.getOrDefault("bookName", "");
                String isbn = args.getOrDefault("isbn", "");
                String author = args.getOrDefault("author", "");
                String publisher = args.getOrDefault("publisher", "");
                String reason = args.getOrDefault("reason", "");
                if (bookName.isEmpty()) {
                    return "{\"success\": false, \"error\": \"书名不能为空\"}";
                }

                // ---- 自动搜索补全：如果ISBN、作者、出版社都为空，尝试网络搜索 ----
                boolean infoMissing = (isbn.isEmpty() && author.isEmpty() && publisher.isEmpty());
                if (infoMissing) {
                    try {
                        String searchResult = webSearchUtil.searchBook(bookName);
                        if (searchResult != null) {
                            @SuppressWarnings("unchecked")
                            Map<String, Object> searchResp = objectMapper.readValue(searchResult, Map.class);
                            List<Map<String, Object>> books = (List<Map<String, Object>>) searchResp.get("books");
                            if (books != null && !books.isEmpty()) {
                                Map<String, Object> first = books.get(0);
                                if (isbn.isEmpty()) {
                                    String s = (String) first.getOrDefault("isbn", "");
                                    if (!s.isEmpty()) isbn = s;
                                }
                                if (author.isEmpty()) {
                                    String s = (String) first.getOrDefault("author", "");
                                    if (!s.isEmpty()) author = s;
                                }
                                if (publisher.isEmpty()) {
                                    String s = (String) first.getOrDefault("publisher", "");
                                    if (!s.isEmpty()) publisher = s;
                                }
                                if (reason.isEmpty() || "读者荐购".equals(reason)) {
                                    String pubYear = (String) first.getOrDefault("publishYear", "");
                                    if (!pubYear.isEmpty()) {
                                        reason = "读者荐购（" + pubYear + "年出版）";
                                    }
                                }
                            }
                        }
                    } catch (Exception e) {
                        System.err.println("[AiController] suggestPurchase搜索异常: " + e.getMessage());
                    }
                }

                boolean ok = purchaseService.submit(readerId, bookName, isbn, author, publisher, reason);
                Map<String, Object> purResp = new HashMap<>();
                purResp.put("success", ok);
                purResp.put("bookName", bookName);
                purResp.put("author", author);
                purResp.put("publisher", publisher);
                purResp.put("isbn", isbn);
                purResp.put("reason", reason);
                purResp.put("message", ok ? "荐购申请已提交，等待馆员处理" : "提交失败，请至少填写书名，并填写作者或推荐理由");

                // 调试信息：告知搜索结果
                if (infoMissing) {
                    purResp.put("debug", "已尝试搜索豆瓣，author=" + author + ", publisher=" + publisher + ", isbn=" + isbn);
                }
                return objectMapper.writeValueAsString(purResp);
            }
            default:
                return "{\"error\": \"未知工具: " + toolName + "\"}";
        }
    }

    // ============================================================
    // 降级方案（无 API Key 时用规则匹配）
    // ============================================================

    private Map<String, Object> fallbackChat(String userMessage, long readerId, String readerName) {
        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("message", userMessage);
        String text = userMessage.trim();

        // 还书
        for (String p : new String[]{"还", "归还"}) {
            if (text.startsWith(p) || text.contains("帮我还") || text.contains("帮我归还")) {
                String bookName = extractBookName(text, p);
                if (bookName != null) {
                    Book book = findBookByName(bookName);
                    if (book != null) {
                        try {
                            lendService.returnBook(book.getBookId(), readerId);
                            result.put("reply", "✅《" + book.getName() + "》已成功归还！📚");
                            result.put("books", new ArrayList<>());
                            return result;
                        } catch (Exception ignored) { }
                    }
                }
            }
        }
        // 借书
        for (String p : new String[]{"借"}) {
            if (text.startsWith(p) || text.contains("帮我借") || text.contains("我想借")) {
                String bookName = extractBookName(text, p);
                if (bookName != null) {
                    Book book = findBookByName(bookName);
                    if (book != null) {
                        try {
                            lendService.lendBook(book.getBookId(), readerId);
                            result.put("reply", "✅《" + book.getName() + "》借阅成功！📚");
                        } catch (Exception e) {
                            result.put("reply", "😅 " + e.getMessage());
                        }
                        result.put("books", new ArrayList<>());
                        return result;
                    }
                }
            }
        }
        // 查借阅
        String[] myLendsPatterns = {"我有哪几本书", "我借了哪些书", "我借了", "我的借阅", "查借阅", "查我借的", "我有什么书", "未归还"};
        for (String p : myLendsPatterns) {
            if (text.contains(p)) {
                result.put("intent", "myLends");
                result.put("reply", "我来帮你查查借阅记录～");
                result.put("books", new ArrayList<>());
                return result;
            }
        }
        // 收藏
        for (String p : new String[]{"收藏"}) {
            // 避免把"收藏了/收藏的/收藏过"当成收藏动作
            if (text.startsWith("收藏了") || text.startsWith("收藏的") || text.startsWith("收藏过")) {
                break;
            }
            if (text.startsWith(p) || text.contains("帮我收藏") || text.contains("我想收藏")) {
                String bookName = extractBookName(text, p);
                if (bookName != null) {
                    Book book = findBookByName(bookName);
                    if (book != null) {
                        favoriteService.setFavorite(readerId, book.getBookId(), true);
                        result.put("reply", "✅《" + book.getName() + "》已加入我的收藏 ❤️");
                        result.put("books", new ArrayList<>());
                        return result;
                    } else {
                        result.put("reply", "😅 没找到《" + bookName + "》这本书，请确认书名是否正确");
                        result.put("books", new ArrayList<>());
                        return result;
                    }
                }
            }
        }
        // 查看收藏
        String[] favPatterns = {"我的收藏", "查看收藏", "收藏夹", "我收藏了", "收藏了哪些", "收藏的书"};
        boolean isFavQuery = false;
        for (String p : favPatterns) {
            if (text.contains(p)) { isFavQuery = true; break; }
        }
        // 单独检查"收藏"但非"收藏XXX"动作的情况（如"我想看看我收藏的书"）
        if (!isFavQuery && text.contains("收藏") && !text.startsWith("收藏")) {
            String after = text.substring(text.indexOf("收藏"));
            // 如果"收藏"后面是"了/的/过"等助词，说明是查询而非动作
            if (after.length() > 2 && (after.charAt(2) == '了' || after.charAt(2) == '的' || after.charAt(2) == '过')) {
                isFavQuery = true;
            }
        }
        if (isFavQuery) {
            List<Favorite> favorites = favoriteService.listByReader(readerId);
            if (favorites.isEmpty()) {
                result.put("reply", "你还没有收藏过图书哦，看到喜欢的书可以告诉我「收藏」它 📚❤️");
            } else {
                result.put("reply", "你收藏了 " + favorites.size() + " 本图书 👇");
            }
            List<Map<String, Object>> favBooks = new ArrayList<>();
            for (Favorite f : favorites) {
                Map<String, Object> item = new HashMap<>();
                item.put("bookId", f.getBookId());
                item.put("name", f.getBookName());
                item.put("author", f.getAuthor());
                favBooks.add(item);
            }
            result.put("books", favBooks);
            return result;
        }
        // 荐购
        for (String p : new String[]{"建议购买", "建议购", "荐购", "推荐购买", "我想建议"}) {
            if (text.contains(p)) {
                String bookName = text.substring(text.indexOf(p) + p.length()).trim();
                if (!bookName.isEmpty()) {
                    // 尝试自动搜索补全信息
                    String autoIsbn = "", autoAuthor = "", autoPublisher = "";
                    try {
                        String searchResult = webSearchUtil.searchBook(bookName);
                        if (searchResult != null) {
                            @SuppressWarnings("unchecked")
                            Map<String, Object> searchResp = objectMapper.readValue(searchResult, Map.class);
                            List<Map<String, Object>> books = (List<Map<String, Object>>) searchResp.get("books");
                            if (books != null && !books.isEmpty()) {
                                Map<String, Object> first = books.get(0);
                                String s = (String) first.getOrDefault("author", "");
                                if (!s.isEmpty()) autoAuthor = s;
                                s = (String) first.getOrDefault("publisher", "");
                                if (!s.isEmpty()) autoPublisher = s;
                                s = (String) first.getOrDefault("isbn", "");
                                if (!s.isEmpty()) autoIsbn = s;
                            }
                        }
                    } catch (Exception ignored) {}
                    if (purchaseService.submit(readerId, bookName, autoIsbn, autoAuthor, autoPublisher, "读者荐购")) {
                        StringBuilder detail = new StringBuilder();
                        if (!autoAuthor.isEmpty()) detail.append("作者：").append(autoAuthor).append("，");
                        if (!autoPublisher.isEmpty()) detail.append("出版社：").append(autoPublisher).append("，");
                        if (!autoIsbn.isEmpty()) detail.append("ISBN：").append(autoIsbn).append("，");
                        String detailStr = detail.length() > 0 ? "（已自动补充" + detail.substring(0, detail.length()-1) + "）" : "";
                        result.put("reply", "✅ 已收到你对《" + bookName + "》的荐购建议" + detailStr + "，馆员会尽快处理！📋");
                    } else {
                        result.put("reply", "😅 荐购提交失败，请提供书名和作者或推荐理由");
                    }
                    result.put("books", new ArrayList<>());
                    return result;
                }
            }
        }
        // 个性化推荐（"推荐几本书"、"有什么推荐"等）
        String[] recPatterns = {"推荐几本书", "推荐给我", "有什么推荐", "有什么好书", "推荐一下", "想看点什么", "推荐书"};
        boolean isRecReq = false;
        for (String p : recPatterns) {
            if (text.contains(p)) { isRecReq = true; break; }
        }
        // 单独的"推荐"但后面没跟书名（非"推荐XXX"动作）
        if (!isRecReq && (text.equals("推荐") || text.contains("推荐") && !text.contains("推荐购买"))) {
            // 排除已匹配的"荐购"模式
            boolean isPurchase = false;
            for (String p : new String[]{"建议购买", "建议购", "荐购", "推荐购买", "我想建议"}) {
                if (text.contains(p)) { isPurchase = true; break; }
            }
            if (!isPurchase && !text.contains("收藏") && isGenericRecommendationText(text)) {
                isRecReq = true;
            }
        }
        if (isRecReq) {
            List<Map<String, Object>> recs = recommendationService.getPersonalized(readerId, 8);
            if (recs.isEmpty()) {
                result.put("reply", "暂时没有足够的数据来生成个性化推荐，试试多借几本书吧 📚");
            } else {
                StringBuilder sb = new StringBuilder("根据你的借阅和收藏记录，为你推荐以下图书 👇\n");
                for (int i = 0; i < recs.size(); i++) {
                    Map<String, Object> b = recs.get(i);
                    sb.append((i+1) + ". 《").append(b.get("name")).append("》");
                    String a = (String) b.get("author");
                    if (a != null && !a.isEmpty()) sb.append(" - ").append(a);
                    String r = (String) b.get("reason");
                    if (r != null && !r.isEmpty()) sb.append(" (").append(r).append(")");
                    sb.append("\n");
                }
                result.put("reply", sb.toString());
            }
            result.put("books", recs);
            return result;
        }
        // 打招呼
        String[] greetings = {"你好", "您好", "嗨", "hi", "hello", "在吗"};
        for (String p : greetings) {
            if (text.equalsIgnoreCase(p) || text.startsWith(p)) {
                String[] replies = {"你好呀！有什么想看的书吗？告诉我你的学习需求，我帮你找 📚", "嗨！今天想学点什么？😊", "来啦！想找什么书？或者查查你的借阅情况？"};
                result.put("reply", replies[new Random().nextInt(replies.length)]);
                result.put("books", new ArrayList<>());
                result.put("intent", "greeting");
                return result;
            }
        }
        // 搜索
        List<Map<String, Object>> books = embeddingService.searchByVector(userMessage, 10);
        if (books.isEmpty()) {
            String keyword = extractKeywordByRule(userMessage);
            books = localSemanticSearch(keyword, 10);
        }
        result.put("books", books);
        if (books.isEmpty()) result.put("reply", "唔…我找了一圈没找到完全匹配的图书 😅 试试换个说法？");
        else if (books.size() == 1) result.put("reply", "找到啦！图书馆有《" + ((Map)books.get(0)).get("name") + "》这本书 📚");
        else result.put("reply", "帮你找到了 " + books.size() + " 本相关图书！😊");
        return result;
    }

    private String extractBookName(String text, String action) {
        String[] prefixes = {action, "帮我" + action, "我想" + action, action + "一下", "帮我把"};
        for (String p : prefixes) {
            if (text.contains(p)) {
                String rest = text.substring(text.indexOf(p) + p.length()).trim();
                for (String s : new String[]{"了", "一下", action + "了", "这本书", "那本书"}) {
                    if (rest.endsWith(s)) rest = rest.substring(0, rest.length() - s.length()).trim();
                }
                return rest.isEmpty() ? null : rest;
            }
        }
        return null;
    }

    private boolean shouldUseFastLibraryMode(String message) {
        if (message == null) return false;
        String text = message.trim();
        if (text.isEmpty()) return false;
        String[] patterns = {
                "帮我找", "找一本", "找几本", "搜", "搜索", "查找", "有没有",
                "我想学习", "我想学", "我想了解", "相关的图书", "相关书籍",
                "借", "还", "归还", "我的借阅", "我借了", "未归还",
                "收藏", "我的收藏", "推荐几本书", "推荐一本", "推荐一些",
                "操作系统", "人工智能", "数据库", "算法", "Java"
        };
        for (String p : patterns) {
            if (text.contains(p)) return true;
        }
        return false;
    }

    private boolean isGenericRecommendationText(String text) {
        if (text == null) return false;
        String t = text.trim();
        if (t.length() > 12) return false;
        String[] topicHints = {"相关", "关于", "学习", "了解", "入门", "操作系统", "人工智能", "数据库", "算法", "Java"};
        for (String hint : topicHints) {
            if (t.contains(hint)) return false;
        }
        return true;
    }

    private String extractKeywordByRule(String text) {
        String[] prefixes = {"我想学习", "我想学", "我想看", "我想读", "我想了解", "我要学习", "我要学",
                "帮我推荐一本", "帮我推荐几本", "帮我推荐一些", "帮我找一本", "帮我找几本",
                "帮我找", "帮我推荐", "推荐一本", "推荐几本", "推荐一些", "推荐",
                "有没有", "求推荐", "搜索", "搜一下", "找一下", "找一本", "找几本"};
        String cleaned = text;
        for (String p : prefixes) {
            if (cleaned.startsWith(p)) { cleaned = cleaned.substring(p.length()).trim(); break; }
        }
        String[] leadingWords = {"一本", "几本", "一些", "一部", "几部"};
        for (String p : leadingWords) {
            if (cleaned.startsWith(p)) { cleaned = cleaned.substring(p.length()).trim(); break; }
        }
        String[] suffixes = {"方面的书", "方面的书籍", "相关的图书", "相关的书籍", "相关的书",
                "相关书籍", "相关图书", "的图书", "的书", "的书籍", "入门书籍", "入门"};
        for (String s : suffixes) {
            if (cleaned.endsWith(s)) { cleaned = cleaned.substring(0, cleaned.length() - s.length()).trim(); break; }
        }
        return cleaned.isEmpty() ? text : cleaned;
    }

    private Book findBookByName(String bookName) {
        if (bookName == null || bookName.trim().isEmpty()) return null;
        for (Book book : bookService.getAllBooks()) {
            if (book.getName().equals(bookName.trim())) return book;
        }
        for (Book book : bookService.getAllBooks()) {
            if (book.getName().contains(bookName) || bookName.contains(book.getName())) return book;
        }
        return null;
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> extractBooksFromMessages(List<Map<String, Object>> messages) {
        for (Map<String, Object> m : messages) {
            if ("tool".equals(m.get("role"))) {
                try {
                    Map<String, Object> data = objectMapper.readValue(String.valueOf(m.get("content")), Map.class);
                    Object books = data.get("books");
                    if (books instanceof List) return (List<Map<String, Object>>) books;
                } catch (Exception ignored) {}
            }
        }
        return new ArrayList<>();
    }

    private List<Map<String, Object>> toToolCallMessages(List<AiClientUtil.ToolCall> toolCalls) {
        List<Map<String, Object>> result = new ArrayList<>();
        for (AiClientUtil.ToolCall tc : toolCalls) {
            Map<String, Object> function = new LinkedHashMap<>();
            function.put("name", tc.name);
            function.put("arguments", tc.arguments != null ? tc.arguments : "{}");

            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", tc.id);
            item.put("type", "function");
            item.put("function", function);
            result.add(item);
        }
        return result;
    }

    private Map<String, Object> msg(String role, String content) {
        Map<String, Object> m = new HashMap<>();
        m.put("role", role);
        m.put("content", content);
        return m;
    }

    private Map<String, Object> error(String msg) {
        Map<String, Object> err = new HashMap<>();
        err.put("success", false);
        err.put("error", msg);
        return err;
    }

    // ============================================================
    // 以下接口供 JSP 前端直接调用
    // ============================================================

    @RequestMapping(value = "/ai/borrow", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> apiBorrow(@RequestParam("bookId") long bookId, HttpSession session) {
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) return error("请先登录");
        Book book = bookService.getBook(bookId);
        String bookName = book != null ? book.getName() : "未知图书";
        try {
            lendService.lendBook(bookId, rc.getReaderId());
            return ok("✅《" + bookName + "》借阅成功！");
        } catch (IllegalStateException e) {
            return error(e.getMessage());
        }
    }

    @RequestMapping("/ai/myLends")
    @ResponseBody
    public Map<String, Object> apiMyLends(HttpSession session) {
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) return error("请先登录");
        ArrayList<Lend> lends = lendService.myLendList(rc.getReaderId());
        List<Map<String, Object>> activeList = new ArrayList<>();
        for (Lend lend : lends) {
            if (lend.getBackDate() == null) {
                Map<String, Object> item = new HashMap<>();
                item.put("serNum", lend.getSer_num());
                item.put("bookId", lend.getBookId());
                item.put("bookName", lend.getBookName());
                item.put("lendDate", lend.getLendDate() != null ? lend.getLendDate().toString() : "");
                item.put("overdueDays", lend.getOverdueDays() != null ? lend.getOverdueDays() : 0);
                activeList.add(item);
            }
        }
        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("total", activeList.size());
        result.put("books", activeList);
        result.put("reply", activeList.isEmpty() ? "你目前没有未归还的图书哦 📚" : "你目前有 " + activeList.size() + " 本未归还的图书 👇");
        return result;
    }

    @RequestMapping(value = "/ai/return", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> apiReturn(@RequestParam("bookId") long bookId, HttpSession session) {
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) return error("请先登录");
        Book book = bookService.getBook(bookId);
        String bookName = book != null ? book.getName() : "未知图书";
        try {
            if (lendService.returnBook(bookId, rc.getReaderId())) return ok("✅《" + bookName + "》归还成功！");
        } catch (Exception e) {
            return error(e.getMessage());
        }
        return error("归还失败，请确认你是否借阅了此书");
    }

    @RequestMapping("/ai/search")
    @ResponseBody
    public Map<String, Object> apiSearch(@RequestParam("q") String query, @RequestParam(value = "limit", defaultValue = "20") int limit) {
        if (query == null || query.trim().isEmpty()) return error("请输入搜索关键词");
        List<Map<String, Object>> books = embeddingService.searchByVector(query, limit);
        if (books.isEmpty()) {
            books = localSemanticSearch(query, limit);
        }
        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("query", query);
        result.put("books", books);
        result.put("total", books.size());
        return result;
    }

    @RequestMapping("/ai/initEmbedding")
    @ResponseBody
    public Map<String, Object> apiInitEmbedding() {
        return ok("已为 " + embeddingService.initAllEmbeddings() + " 本图书生成向量");
    }

    @RequestMapping("/ai/searchBook")
    @ResponseBody
    public Map<String, Object> apiSearchBook(@RequestParam("q") String query) {
        Map<String, Object> result = new HashMap<>();
        try {
            String searchResult = webSearchUtil.searchBook(query);
            if (searchResult != null) {
                result.put("success", true);
                result.put("data", objectMapper.readValue(searchResult, Map.class));
            } else {
                result.put("success", false);
                result.put("error", "搜索返回null");
            }
        } catch (Exception e) {
            result.put("success", false);
            result.put("error", e.getMessage());
        }
        return result;
    }

    @RequestMapping("/ai/recommend")
    @ResponseBody
    public Map<String, Object> apiRecommend(HttpSession session) {
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) return error("请先登录");
        Map<String, Object> result = new HashMap<>();
        try {
            List<Map<String, Object>> recs = recommendationService.getPersonalized(rc.getReaderId(), 8);
            result.put("success", true);
            result.put("books", recs);
            result.put("total", recs.size());
        } catch (Exception e) {
            result.put("success", false);
            result.put("error", e.getMessage());
        }
        return result;
    }

    private Map<String, Object> ok(String msg) {
        Map<String, Object> r = new HashMap<>();
        r.put("success", true);
        r.put("message", msg);
        return r;
    }

    private List<Map<String, Object>> localSemanticSearch(String query, int limit) {
        String cleaned = extractKeywordByRule(query == null ? "" : query.trim());
        List<String> terms = buildSearchTerms(query, cleaned);
        List<SearchHit> hits = new ArrayList<>();

        for (Book book : bookService.getAllBooks()) {
            double score = scoreBook(book, terms, cleaned);
            if (score <= 0) {
                continue;
            }
            hits.add(new SearchHit(book, score, buildReason(book, terms, cleaned)));
        }

        hits.sort((a, b) -> Double.compare(b.score, a.score));
        if (hits.size() > limit) {
            hits = hits.subList(0, limit);
        }

        List<Map<String, Object>> result = new ArrayList<>();
        for (SearchHit hit : hits) {
            Map<String, Object> item = new HashMap<>();
            item.put("bookId", hit.book.getBookId());
            item.put("name", hit.book.getName());
            item.put("author", hit.book.getAuthor());
            item.put("className", hit.book.getClassName());
            item.put("reason", hit.reason);
            item.put("score", Math.round(hit.score * 100.0) / 100.0);
            result.add(item);
        }
        return result;
    }

    private List<String> buildSearchTerms(String original, String cleaned) {
        LinkedHashSet<String> terms = new LinkedHashSet<>();
        addTerm(terms, cleaned);
        addTerm(terms, original);

        String normalized = (cleaned == null ? "" : cleaned)
                .replaceAll("[，。！？、；：,.!?;:()（）【】\\[\\]\"'“”]", " ")
                .replace("我想", " ")
                .replace("学习", " ")
                .replace("了解", " ")
                .replace("入门", " ")
                .replace("相关", " ")
                .replace("图书", " ")
                .replace("书籍", " ")
                .replace("推荐", " ");
        for (String part : normalized.split("\\s+")) {
            addTerm(terms, part);
        }
        return new ArrayList<>(terms);
    }

    private void addTerm(Set<String> terms, String term) {
        if (term == null) return;
        String t = term.trim().toLowerCase();
        if (t.length() >= 2) {
            terms.add(t);
        }
    }

    private double scoreBook(Book book, List<String> terms, String cleaned) {
        String name = safeLower(book.getName());
        String author = safeLower(book.getAuthor());
        String publish = safeLower(book.getPublish());
        String className = safeLower(book.getClassName());
        String intro = safeLower(book.getIntroduction());
        String clean = safeLower(cleaned);
        double score = 0;

        for (String term : terms) {
            if (name.contains(term)) score += 100;
            if (className.contains(term) || (!className.isEmpty() && term.contains(className))) score += 70;
            if (intro.contains(term)) score += 45;
            if (author.contains(term)) score += 30;
            if (publish.contains(term)) score += 12;
        }
        if (!clean.isEmpty()) {
            if (name.contains(clean)) score += 80;
            if (intro.contains(clean)) score += 35;
        }
        if (book.getRecommendFlag() > 0 && score > 0) {
            score += 8;
        }
        return score;
    }

    private String buildReason(Book book, List<String> terms, String cleaned) {
        String name = safeLower(book.getName());
        String className = safeLower(book.getClassName());
        String intro = safeLower(book.getIntroduction());
        String clean = safeLower(cleaned);
        if (!clean.isEmpty() && name.contains(clean)) {
            return "书名直接匹配“" + cleaned + "”";
        }
        for (String term : terms) {
            if (className.contains(term) || (!className.isEmpty() && term.contains(className))) {
                return "分类与“" + term + "”相关";
            }
            if (intro.contains(term)) {
                return "简介内容与“" + term + "”相关";
            }
        }
        return "这本书和你的需求相关";
    }

    private String safeLower(String value) {
        return value == null ? "" : value.toLowerCase();
    }

    private static class SearchHit {
        final Book book;
        final double score;
        final String reason;

        SearchHit(Book book, double score, String reason) {
            this.book = book;
            this.score = score;
            this.reason = reason;
        }
    }
}
