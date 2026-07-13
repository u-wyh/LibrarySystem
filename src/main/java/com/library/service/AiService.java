/**
 * 作用：AI 服务，封装 AI 阅读助手和智能语义搜索的业务逻辑。
 *      含三层降级：Embedding 检索 → LLM 关键词 + SQL LIKE → 普通 SQL LIKE。
 */
package com.library.service;

import com.library.bean.Book;
import com.library.dao.BookDao;
import com.library.util.AiClientUtil;
import com.library.util.EmbeddingUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
public class AiService {

    @Autowired
    private AiClientUtil aiClient;

    @Autowired
    private EmbeddingUtil embeddingUtil;

    @Autowired
    private EmbeddingService embeddingService;

    @Autowired
    private BookDao bookDao;

    // ============================================================
    // AI 对话主入口
    // ============================================================

    /**
     * AI 对话分析：理解用户输入，返回意图 + 相关数据。
     *
     * 返回的 Map 包含：
     *   intent     - search / myLends / borrow / return / greeting
     *   reply      - AI 的暖心回复文案
     *   books      - 找书结果（仅 search 意图）
     *   targetBook - 操作目标图书（borrow/return 意图）
     *   keywords   - 提取到的关键词
     */
    public Map<String, Object> aiChat(String message) {
        Map<String, Object> result = new HashMap<>();

        // 1. 意图识别
        Intent intent = detectIntent(message);
        result.put("intent", intent.type);
        result.put("keywords", intent.keywords);

        // 2. 按意图处理
        switch (intent.type) {
            case "greeting":
                result.put("reply", generateGreeting());
                result.put("books", new ArrayList<>());
                return result;

            case "myLends":
                result.put("books", new ArrayList<>());
                String[] myLendReplies = {
                        "好的！我来帮你查查借阅记录～",
                        "马上查查你借了哪些书！",
                        "看看你的借阅情况 👇"
                };
                result.put("reply", myLendReplies[new Random().nextInt(myLendReplies.length)]);
                return result;

            case "borrow":
                return handleBorrowIntent(intent, result);

            case "return":
                return handleReturnIntent(intent, result);

            default: // search
                return handleSearchIntent(message, intent, result);
        }
    }

    // ============================================================
    // 各意图处理
    // ============================================================

    private Map<String, Object> handleBorrowIntent(Intent intent, Map<String, Object> result) {
        String bookName = intent.bookName;
        // 尝试精确匹配书名
        Book book = findBookByName(bookName);
        if (book != null) {
            Map<String, Object> target = new HashMap<>();
            target.put("bookId", book.getBookId());
            target.put("bookName", book.getName());
            result.put("targetBook", target);
            result.put("books", new ArrayList<>());
            String[] replies = {
                    "好的，我来帮你借《" + book.getName() + "》！",
                    "马上帮你借《" + book.getName() + "》～",
                    "借《" + book.getName() + "》是吧，交给我！"
            };
            result.put("reply", replies[new Random().nextInt(replies.length)]);
        } else {
            result.put("books", new ArrayList<>());
            result.put("targetBook", null);
            String[] replies = {
                    "我找了一下，没找到叫《" + bookName + "》的书 😅 你是不是记错名字了？",
                    "图书馆里好像没有《" + bookName + "》这本书，要不你换个书名试试？",
                    "唔…没找到《" + bookName + "》，你确认一下书名对吗？"
            };
            result.put("reply", replies[new Random().nextInt(replies.length)]);
        }
        return result;
    }

    private Map<String, Object> handleReturnIntent(Intent intent, Map<String, Object> result) {
        String bookName = intent.bookName;
        Book book = findBookByName(bookName);
        if (book != null) {
            Map<String, Object> target = new HashMap<>();
            target.put("bookId", book.getBookId());
            target.put("bookName", book.getName());
            result.put("targetBook", target);
            result.put("books", new ArrayList<>());
            String[] replies = {
                    "好的，我来帮你归还《" + book.getName() + "》！",
                    "马上帮你还《" + book.getName() + "》～",
                    "还《" + book.getName() + "》是吧，交给我！"
            };
            result.put("reply", replies[new Random().nextInt(replies.length)]);
        } else {
            result.put("books", new ArrayList<>());
            result.put("targetBook", null);
            String[] replies = {
                    "我找了一下，没找到叫《" + bookName + "》的书 😅",
                    "图书馆没有《" + bookName + "》这本书记录哦"
            };
            result.put("reply", replies[new Random().nextInt(replies.length)]);
        }
        return result;
    }

    private Map<String, Object> handleSearchIntent(String message, Intent intent, Map<String, Object> result) {
        List<String> keywords = intent.keywords;
        if (keywords.isEmpty()) {
            keywords = extractKeywordsByRule(message);
        }
        if (keywords.isEmpty()) {
            keywords = Collections.singletonList(message);
        }

        List<Map<String, Object>> books = searchBooksByKeywords(keywords, null);
        for (Map<String, Object> book : books) {
            String name = (String) book.get("name");
            String className = (String) book.get("className");
            String author = (String) book.get("author");
            book.put("reason", generateFriendlyReason(name, className, author, keywords));
        }
        result.put("books", books);
        result.put("reply", generateReply(message, keywords, books));
        return result;
    }

    // ============================================================
    // 意图识别
    // ============================================================

    private static class Intent {
        String type;       // search / myLends / borrow / return / greeting
        String bookName;   // 操作目标书名（borrow/return 时有效）
        List<String> keywords; // 搜索关键词
        Intent(String type) { this.type = type; this.keywords = new ArrayList<>(); }
    }

    private Intent detectIntent(String message) {
        if (message == null || message.trim().isEmpty()) {
            return new Intent("search");
        }
        String text = message.trim();

        // 打招呼
        String[] greetingPatterns = {"你好", "您好", "嗨", "hi", "hello", "在吗", "在不在"};
        for (String p : greetingPatterns) {
            if (text.equalsIgnoreCase(p) || text.startsWith(p + "啊") || text.startsWith(p + "呀")) {
                return new Intent("greeting");
            }
        }

        // 还书 + 指定书名："归还操作系统导论" "还书操作系统概念" "把操作系统导论还了"
        Intent returnIntent = tryExtractBorrowReturn(text, "还");
        if (returnIntent != null) return returnIntent;

        // 借书 + 指定书名："帮我借操作系统概念" "借书操作系统导论" "我想借TCP"
        Intent borrowIntent = tryExtractBorrowReturn(text, "借");
        if (borrowIntent != null) return borrowIntent;

        // 查借阅
        String[] myLendsPatterns = {
                "我有哪几本书", "我借了哪些书", "我借了", "我的借阅",
                "我借的书", "查借阅", "查看借阅", "查我借的",
                "我有什么书", "我手上", "我当前借", "未归还",
                "借了什么书", "借了哪些"
        };
        for (String p : myLendsPatterns) {
            if (text.contains(p)) {
                return new Intent("myLends");
            }
        }

        // 还书（无指定书名）
        String[] returnPatterns = {"我要还书", "帮我还书", "怎么还书", "我想还"};
        for (String p : returnPatterns) {
            if (text.contains(p)) {
                return new Intent("return");
            }
        }

        // 借书（无指定书名）
        String[] borrowPatterns = {"我要借书", "帮我借书", "我想借书", "怎么借书"};
        for (String p : borrowPatterns) {
            if (text.contains(p)) {
                return new Intent("borrow");
            }
        }

        // 默认：找书
        Intent search = new Intent("search");
        search.keywords = extractKeywordsByRule(text);
        return search;
    }

    /**
     * 从"还XXX"或"借XXX"中提取书名。
     */
    private Intent tryExtractBorrowReturn(String text, String action) {
        // 模式1：开头 → "还操作系统导论" "借操作系统概念"
        if (text.startsWith(action)) {
            String rest = text.substring(action.length()).trim();
            if (!rest.isEmpty() && rest.length() >= 2) {
                Intent intent = new Intent(action.equals("还") ? "return" : "borrow");
                intent.bookName = cleanBookName(rest);
                return intent;
            }
        }

        // 模式2：包含关键词 → "帮我还操作系统导论" "把操作系统导论还了" "帮我借操作系统导论" "我想借操作系统导论"
        String[] prefixPatterns = { "帮我" + action, "把", "我想" + action, "我要" + action, action + "一下", "帮我把" };
        for (String prefix : prefixPatterns) {
            if (text.contains(prefix)) {
                int idx = text.indexOf(prefix);
                String rest = text.substring(idx + prefix.length()).trim();
                // 去掉后缀
                String[] suffixes = { "了", "一下", "还了", "一下还了" };
                for (String s : suffixes) {
                    if (rest.endsWith(s)) {
                        rest = rest.substring(0, rest.length() - s.length()).trim();
                        break;
                    }
                }
                if (!rest.isEmpty() && rest.length() >= 2) {
                    Intent intent = new Intent(action.equals("还") ? "return" : "borrow");
                    intent.bookName = cleanBookName(rest);
                    return intent;
                }
            }
        }

        // 模式3：含"还"或"借"且后跟书名 → "帮我归还操作系统导论" "帮我借阅操作系统导论"
        String[] fullActions = action.equals("还")
                ? new String[]{"归还", "还书", "还了"}
                : new String[]{"借阅", "借书", "借了", "帮我借"};
        for (String fa : fullActions) {
            if (text.contains(fa)) {
                int idx = text.indexOf(fa);
                String rest = text.substring(idx + fa.length()).trim();
                if (!rest.isEmpty() && rest.length() >= 2) {
                    Intent intent = new Intent(action.equals("还") ? "return" : "borrow");
                    intent.bookName = cleanBookName(rest);
                    return intent;
                }
            }
        }

        return null;
    }

    /**
     * 清理书名：去掉书名号、标点、空白。
     */
    private String cleanBookName(String raw) {
        String cleaned = raw;
        // 去掉书名号
        cleaned = cleaned.replace("《", "").replace("》", "");
        cleaned = cleaned.replace("「", "").replace("」", "");
        // 去掉常见后缀
        String[] suffixes = { "了", "一下", "还了", "借了", "这本书", "那本书" };
        for (String s : suffixes) {
            if (cleaned.endsWith(s)) {
                cleaned = cleaned.substring(0, cleaned.length() - s.length()).trim();
                break;
            }
        }
        // 去掉末尾标点
        while (cleaned.endsWith("。") || cleaned.endsWith("，") || cleaned.endsWith("！") || cleaned.endsWith("？") || cleaned.endsWith(".")) {
            cleaned = cleaned.substring(0, cleaned.length() - 1).trim();
        }
        return cleaned.trim();
    }

    /**
     * 模糊匹配书名（支持部分匹配）。
     */
    private Book findBookByName(String bookName) {
        if (bookName == null || bookName.trim().isEmpty()) return null;
        // 先精确匹配
        for (Book book : bookDao.getAllBooks()) {
            if (book.getName().equals(bookName)) {
                return book;
            }
        }
        // 再模糊匹配
        for (Book book : bookDao.getAllBooks()) {
            if (book.getName().contains(bookName) || bookName.contains(book.getName())) {
                return book;
            }
        }
        return null;
    }

    // ============================================================
    // 打招呼
    // ============================================================

    private String generateGreeting() {
        String[] greetings = {
                "你好呀！有什么想看的书吗？告诉我你的学习需求，我帮你找 📚",
                "嗨！今天想学点什么？直接告诉我就行 😊",
                "你好！我是 AI 阅读助手，想找书、借书、还书都可以找我～",
                "来啦！想找什么书？或者查查你的借阅情况？",
                "嗨嗨～ 有什么需要帮忙的吗？搜书、借书、还书都行哦 ✨"
        };
        return greetings[new Random().nextInt(greetings.length)];
    }

    // ============================================================
    // 关键词提取（不带 LLM 的规则方式）
    // ============================================================

    private List<String> extractKeywordsByRule(String message) {
        if (message == null || message.trim().isEmpty()) {
            return new ArrayList<>();
        }
        String text = message.trim();

        String[] segments = text.split("[，,。.！!？?；;]");
        String mainPart = "";
        for (String seg : segments) {
            if (seg.length() > mainPart.length()) {
                mainPart = seg;
            }
        }
        if (mainPart.isEmpty()) mainPart = text;

        String[] prefixes = {
            "我想学习", "我想学", "我想看", "我想读", "我想了解",
            "我要学习", "我要学", "我要看", "我要读",
            "帮我找", "帮我推荐", "帮我找找",
            "推荐", "有没有", "求推荐",
            "有没有关于", "找一下", "找一本",
            "给我推荐", "给我找", "搜索", "搜一下"
        };
        String[] suffixes = {
            "方面的书", "方面的书籍", "方面的图书",
            "的书", "的书籍", "的图书",
            "相关书籍", "相关图书", "相关内容",
            "入门书籍", "入门书", "入门",
            "经典教材", "经典书籍",
            "有什么推荐", "有什么书"
        };

        String cleaned = mainPart;
        for (String p : prefixes) {
            if (cleaned.startsWith(p)) {
                cleaned = cleaned.substring(p.length()).trim();
                break;
            }
        }
        for (String s : suffixes) {
            if (cleaned.endsWith(s)) {
                cleaned = cleaned.substring(0, cleaned.length() - s.length()).trim();
                break;
            }
        }

        if (cleaned.isEmpty()) cleaned = mainPart;

        List<String> result = new ArrayList<>();
        String[] words = cleaned.split("[\\s,，、]");
        for (String w : words) {
            w = w.trim();
            if (!w.isEmpty() && w.length() >= 2) {
                result.add(w);
            }
        }
        if (result.size() > 3) result = result.subList(0, 2);
        if (result.isEmpty() && !cleaned.isEmpty()) result.add(cleaned);

        return result;
    }

    // ============================================================
    // 搜索与推荐理由
    // ============================================================

    private List<Map<String, Object>> searchBooksByKeywords(List<String> keywords, String reason) {
        Set<Long> seenBookIds = new LinkedHashSet<>();
        List<Book> matchedBooks = new ArrayList<>();

        for (String keyword : keywords) {
            if (bookDao.matchBook(keyword) > 0) {
                for (Book book : bookDao.queryBook(keyword)) {
                    if (!seenBookIds.contains(book.getBookId())) {
                        seenBookIds.add(book.getBookId());
                        matchedBooks.add(book);
                    }
                }
            }
        }

        List<Map<String, Object>> result = new ArrayList<>();
        for (Book book : matchedBooks) {
            Map<String, Object> item = new HashMap<>();
            item.put("bookId", book.getBookId());
            item.put("name", book.getName());
            item.put("author", book.getAuthor());
            item.put("publish", book.getPublish());
            item.put("className", book.getClassName());
            item.put("introduction", book.getIntroduction() != null
                    ? book.getIntroduction().length() > 100
                    ? book.getIntroduction().substring(0, 100) + "..."
                    : book.getIntroduction()
                    : "");
            item.put("reason", generateFriendlyReason(book.getName(), book.getClassName(), book.getAuthor(), keywords));
            item.put("score", 0.85);
            result.add(item);
        }

        return result.size() > 20 ? result.subList(0, 20) : result;
    }

    private String generateFriendlyReason(String bookName, String className, String author, List<String> keywords) {
        if (keywords == null || keywords.isEmpty()) return "图书馆精选推荐";
        String keyword = keywords.get(0);

        if (className != null && (className.contains(keyword) || keyword.contains(className))) {
            return "你感兴趣的是「" + className + "」领域的书，这本正好对口！";
        }
        if (author != null && !author.isEmpty() && !"佚名".equals(author)) {
            String[] authorPatterns = {
                "这是 " + author + " 的作品，质量有保障",
                author + " 写的，口碑很不错",
                "推荐这本 " + author + " 的经典作品"
            };
            return authorPatterns[new Random().nextInt(authorPatterns.length)];
        }
        String[] genericReasons = {
            "这本书和「" + keyword + "」关系密切，值得一读",
            "内容涵盖「" + keyword + "」相关知识，适合你目前的需求",
            "很多读者都推荐这本「" + keyword + "」相关的书"
        };
        return genericReasons[new Random().nextInt(genericReasons.length)];
    }

    private String generateReply(String userMessage, List<String> keywords, List<Map<String, Object>> books) {
        String topic = keywords.isEmpty() ? userMessage : keywords.get(0);

        if (books.isEmpty()) {
            String[] noResultReplies = {
                "唔…我翻遍了图书馆的藏书，暂时没找到完全匹配「%s」的图书 😅 要不要换个说法试试？",
                "有点抱歉，关于「%s」暂时没有找到合适的书。要不你试试搜一下更宽泛的关键词？",
                "我找了一圈，图书馆目前还没有「%s」的藏书，试试搜相关的主题吧！"
            };
            String[] suggestions = {
                "试试搜「计算机网络」或「编程入门」",
                "比如搜「数据结构」或「算法」也许有惊喜",
                "搜一下「人工智能」或「机器学习」看看"
            };
            Random rand = new Random();
            return String.format(noResultReplies[rand.nextInt(noResultReplies.length)], topic)
                    + " " + suggestions[rand.nextInt(suggestions.length)];
        }

        if (books.size() == 1) {
            Map<String, Object> book = books.get(0);
            String[] singleReplies = {
                "找到啦！图书馆有《%s》这本书，我觉得很适合你哦 📚 我可以帮你借阅，需要吗？",
                "太好啦！我发现了一本《%s》，和你的需求很匹配！要借吗？",
                "找到了！推荐你读《%s》😊 说借我就帮你操作～"
            };
            return String.format(singleReplies[new Random().nextInt(singleReplies.length)], book.get("name"));
        }

        String[] multiReplies = {
            "帮你找到了 %d 本关于「%s」的书！看看有没有中意的 📚 告诉我想借哪本～",
            "找到 %d 本相关图书！我挑了一些和「%s」有关的，你看看喜欢哪本？",
            "哇，找到 %d 本书跟「%s」相关！告诉我要借哪本，我来帮你操作 👇"
        };
        return String.format(multiReplies[new Random().nextInt(multiReplies.length)], books.size(), topic);
    }

    // ============================================================
    // 智能语义搜索（功能 7）
    // ============================================================

    public List<Map<String, Object>> smartSearch(String query, int limit) {
        if (embeddingUtil.isConfigured() && embeddingService.isInitialized()) {
            List<Map<String, Object>> vectorResults = embeddingService.searchByVector(query, limit);
            if (!vectorResults.isEmpty()) return vectorResults;
        }

        if (aiClient.isConfigured()) {
            String systemPrompt = "你是一个图书搜索助手。请从用户的阅读需求中提取 1-3 个关键词，"
                    + "只返回 JSON：{\"keywords\": [\"关键词1\", \"关键词2\"]}";
            String reply = aiClient.chat(systemPrompt, query);
            if (reply != null) {
                try {
                    int start = reply.indexOf('{');
                    int end = reply.lastIndexOf('}');
                    if (start >= 0 && end > start) {
                        String json = reply.substring(start, end + 1);
                        @SuppressWarnings("unchecked")
                        Map<String, Object> map = new com.fasterxml.jackson.databind.ObjectMapper().readValue(json, Map.class);
                        @SuppressWarnings("unchecked")
                        List<String> keywords = (List<String>) map.get("keywords");
                        if (keywords != null && !keywords.isEmpty()) {
                            List<Map<String, Object>> kwResults = searchBooksByKeywords(keywords, null);
                            if (!kwResults.isEmpty()) {
                                return kwResults.size() > limit ? kwResults.subList(0, limit) : kwResults;
                            }
                        }
                    }
                } catch (Exception ignored) {}
            }
        }

        List<Map<String, Object>> fallback = new ArrayList<>();
        if (bookDao.matchBook(query) > 0) {
            for (Book book : bookDao.queryBook(query)) {
                Map<String, Object> item = new HashMap<>();
                item.put("bookId", book.getBookId());
                item.put("name", book.getName());
                item.put("author", book.getAuthor());
                item.put("publish", book.getPublish());
                item.put("className", book.getClassName());
                item.put("introduction", book.getIntroduction());
                item.put("score", 0.8);
                fallback.add(item);
            }
        }
        return fallback.size() > limit ? fallback.subList(0, limit) : fallback;
    }
}
