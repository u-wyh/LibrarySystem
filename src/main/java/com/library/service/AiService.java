/**
 * 作用：AI 服务。基于 LLM Tool Calling 实现智能对话。
 *      定义图书系统的工具（searchBooks / borrowBook / returnBook / listMyLends），
 *      LLM 自主决策调用哪个工具，执行结果再给 LLM 生成自然回复。
 */
package com.library.service;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.bean.Book;
import com.library.bean.Lend;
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
    // 工具定义（返回给 LLM 的 tools 描述）
    // ============================================================

    public List<Map<String, Object>> getTools() {
        List<Map<String, Object>> tools = new ArrayList<>();

        // 1. searchBooks
        tools.add(toolSpec(
                "searchBooks",
                "搜索图书馆中的图书。只有当读者明确想要找书、搜书、查有哪些书时调用。如果读者问的是某本书的故事内容、作者介绍等知识性问题，不要调用此工具。",
                mapOf(
                    "type", "object",
                    "properties", mapOf(
                        "query", mapOf("type", "string", "description", "搜索关键词，如'操作系统'、'TCP/IP'、'人工智能入门'")
                    ),
                    "required", listOf("query")
                )
        ));

        // 2. borrowBook
        tools.add(toolSpec(
                "borrowBook",
                "为当前登录读者借阅指定图书。当用户说'借XXX'、'帮我借'时调用。需要先查 bookId。",
                mapOf(
                    "type", "object",
                    "properties", mapOf(
                        "bookName", mapOf("type", "string", "description", "要借的图书名称")
                    ),
                    "required", listOf("bookName")
                )
        ));

        // 3. returnBook
        tools.add(toolSpec(
                "returnBook",
                "为当前登录读者归还指定图书。当用户说'还XXX'、'归还'时调用。需要先查 bookId。",
                mapOf(
                    "type", "object",
                    "properties", mapOf(
                        "bookName", mapOf("type", "string", "description", "要归还的图书名称")
                    ),
                    "required", listOf("bookName")
                )
        ));

        // 4. listMyBorrowedBooks
        tools.add(toolSpec(
                "listMyBorrowedBooks",
                "查看当前读者已借阅未归还的图书列表。当用户说'我借了哪些书'、'我的借阅'、'查借阅'时调用。无需参数。",
                mapOf(
                    "type", "object",
                    "properties", mapOf("dummy", mapOf("type", "string", "description", "占位")),
                    "required", listOf()
                )
        ));

        // 5. searchWeb — 网络搜索图书信息
        tools.add(toolSpec(
                "searchWeb",
                "搜索网络获取准确的图书信息（ISBN、作者、出版社、出版年份等）。"
                + "当你需要查询某本书的详细信息（尤其是用户要求荐购时），请先调用此工具获取准确数据，"
                + "再将获取到的信息传递给 suggestPurchase 工具。"
                + "例如：用户说'建议购红楼梦'，你应该先调用 searchWeb('红楼梦') 获取该书准确信息，"
                + "然后将查到的作者、出版社、ISBN 等信息填入 suggestPurchase。",
                mapOf(
                    "type", "object",
                    "properties", mapOf(
                        "query", mapOf("type", "string", "description", "搜索关键词，如'红楼梦 作者 ISBN 出版社'或'三体 刘慈欣 ISBN'")
                    ),
                    "required", listOf("query")
                )
        ));

        // 6. fetchWebPage — 获取网页内容
        tools.add(toolSpec(
                "fetchWebPage",
                "获取指定 URL 的网页文本内容。当你想从豆瓣、百度百科等网站获取详细的图书介绍、目录、书评时使用。"
                + "通常在 searchWeb 返回的图书信息不够详细时，你可以从结果中提取 URL 再调用此工具获取更详细内容。",
                mapOf(
                    "type", "object",
                    "properties", mapOf(
                        "url", mapOf("type", "string", "description", "要获取的完整网页 URL，如 https://book.douban.com/subject/1007305/")
                    ),
                    "required", listOf("url")
                )
        ));

        // 7. addFavorite — 收藏图书
        tools.add(toolSpec(
                "addFavorite",
                "收藏指定的图书。当用户说'收藏XXX'、'帮我收藏'时调用。",
                mapOf(
                    "type", "object",
                    "properties", mapOf(
                        "bookName", mapOf("type", "string", "description", "要收藏的图书名称")
                    ),
                    "required", listOf("bookName")
                )
        ));

        // 8. listMyFavorites — 查看我的收藏
        tools.add(toolSpec(
                "listMyFavorites",
                "查看当前读者已收藏的图书列表。当用户说'我的收藏'、'收藏了哪些书'、'查看收藏'时调用。无需参数。",
                mapOf(
                    "type", "object",
                    "properties", mapOf("dummy", mapOf("type", "string", "description", "占位")),
                    "required", listOf()
                )
        ));

        // 9. recommendBooks — 个性化推荐
        tools.add(toolSpec(
                "recommendBooks",
                "为当前登录读者生成个性化图书推荐。当用户说'推荐几本书'、'有什么推荐'、'推荐给我'、'我想看点什么'时调用。"
                + "会根据读者的借阅历史、收藏、评分等行为数据，结合图书分类和智能分析，推荐最合适的图书。"
                + "无需参数，自动获取当前读者的个性化推荐。",
                mapOf(
                    "type", "object",
                    "properties", mapOf("dummy", mapOf("type", "string", "description", "占位")),
                    "required", listOf()
                )
        ));

        // 10. suggestPurchase — 图书荐购
        tools.add(toolSpec(
                "suggestPurchase",
                "向图书馆提交图书荐购/采购建议。\n"
                + "🚨 **重要：调用此工具前，必须先调用 searchWeb 验证该书是否存在！**\n"
                + "只有 searchWeb 返回了准确的图书信息（作者、出版社、ISBN等），才能调用此工具提交。\n"
                + "如果 searchWeb 没有找到该书或信息不匹配，应向读者说明情况并请读者确认，不要盲目提交。\n"
                + "读者说'建议购买成绩修老师的数学分析'时，书名=数学分析，作者=成绩修，不要整句当书名。",
                mapOf(
                    "type", "object",
                    "properties", mapOf(
                        "bookName", mapOf("type", "string", "description", "荐购的图书名称"),
                        "isbn", mapOf("type", "string", "description", "图书ISBN号（可选，尽量补充）"),
                        "author", mapOf("type", "string", "description", "作者（可选，尽量补充）"),
                        "publisher", mapOf("type", "string", "description", "出版社（可选，尽量补充）"),
                        "reason", mapOf("type", "string", "description", "荐购原因（可选，用户没有明确说明原因时可填空字符串）")
                    ),
                    "required", listOf("bookName")
                )
        ));

        return tools;
    }

    // ============================================================
    // 系统提示词
    // ============================================================

    public String getSystemPrompt(String readerName) {
        return "你是上海大学图书管理系统的 AI 阅读助手。你的名字叫小图。\n"
                + "当前登录读者：" + (readerName != null ? readerName : "未知") + "\n\n"
                + "## 你的能力\n"
                + "你可以调用以下工具来帮助读者：\n"
                + "- searchBooks(query)：搜索图书\n"
                + "- borrowBook(bookName)：借书\n"
                + "- returnBook(bookName)：还书\n"
                + "- listMyBorrowedBooks()：查看我的借阅\n"
                + "- addFavorite(bookName)：收藏图书\n"
                + "- listMyFavorites()：查看我的收藏\n"
                + "- searchWeb(query)：搜索网络获取准确的图书信息\n"
                + "- fetchWebPage(url)：获取网页详细内容\n"
                + "- recommendBooks()：获取个性化图书推荐（根据你的借阅和收藏历史）\n"
                + "- suggestPurchase(bookName, author, publisher, isbn, reason)：提交图书荐购建议\n\n"
                + "## 对话风格\n"
                + "- 用中文、亲切、自然的语气回复，像是图书馆的朋友在和你聊天\n"
                + "- 不要用机械的列表格式，用口语化的方式描述\n"
                + "- 如果一本书有作者和分类，告诉读者\n"
                + "- 借书/还书成功时表示祝贺和提醒\n"
                + "- 失败时表示歉意并说明原因\n"
                + "- 可以闲聊、打招呼、推荐图书\n"
                + "- 控制回复长度，不要太长\n\n"
                + "## 重要规则\n"
                + "- 如果读者问的是图书内容、故事梗概、作者介绍等**知识性问题**，直接用你的知识回答，不需要调用 searchBooks\n"
                + "- 如果读者想**找书、借书、还书**，才调用对应的工具\n"
                + "- 如果读者说**收藏XXX**，调用 addFavorite 工具\n"
                + "- 如果读者说**我的收藏**/**查看收藏**/**我收藏了哪些书**/**收藏了哪些书**/**我想看看我收藏的书**，调用 listMyFavorites 工具\n"
                + "- 如果读者说**推荐几本书**/**有什么推荐**/**推荐给我**/**我想看点书**/**有什么好书**，调用 recommendBooks 工具\n"
                + "- 如果读者说**建议购XXX**/**荐购XXX**/**推荐购买XXX**/**建议购买XXX**，这是图书荐购需求\n"
                + "  - **🚨 必须遵守以下流程（非常重要）：**\n"
                + "    1. **先调用 searchWeb 搜索该书**，验证这本书是否真实存在\n"
                + "    2. 如果 searchWeb 返回了图书信息（有作者、ISBN 等），说明书存在 → 再调用 suggestPurchase 提交\n"
                + "    3. 如果 searchWeb **没有找到**该书的准确信息，或搜索结果明显不匹配 → **不要提交荐购！** 改为询问用户：'我没找到这本书的准确信息，请确认一下书名和作者是否正确？'\n"
                + "  - 📝 **提取书名的技巧**：用户说'建议购买成绩修老师的数学分析'，书名是'数学分析'，作者是'成绩修'，不要整句当书名\n"
                + "  - 例如：用户说'建议购红楼梦' → 先 searchWeb('红楼梦') 查到准确信息 → 再 suggestPurchase\n"
                + "  - 如果 searchWeb 搜索结果不够详细，可以再调用 fetchWebPage 获取更多信息\n"
                + "  - 如果读者没有提供荐购原因，reason参数传空字符串即可\n"
                + "- 读者问'水浒传讲了一个什么故事' → 直接回答故事梗概，不调工具\n"
                + "- 读者问'帮我找本水浒传' → 调用 searchBooks 搜索\n"
                + "- 不要编造图书信息，所有图书数据必须通过工具获取\n"
                + "- 如果用户只说'借书'没说书名，引导他说出书名";
    }

    // ============================================================
    // 工具执行器
    // ============================================================

    public class AiToolExecutor implements AiClientUtil.ToolExecutor {
        private final long readerId;
        private final String readerName;

        public AiToolExecutor(long readerId, String readerName) {
            this.readerId = readerId;
            this.readerName = readerName;
        }

        @Override
        public String execute(String toolName, String argumentsJson) {
            try {
                switch (toolName) {
                    case "searchBooks": return executeSearch(argumentsJson);
                    case "borrowBook": return executeBorrow(argumentsJson);
                    case "returnBook": return executeReturn(argumentsJson);
                    case "listMyBorrowedBooks": return executeListMyBooks();
                    default: return "{\"error\": \"未知工具: " + toolName + "\"}";
                }
            } catch (Exception e) {
                return "{\"error\": \"" + e.getMessage().replace("\"", "'") + "\"}";
            }
        }

        private String executeSearch(String args) throws Exception {
            Map<String, String> map = objectMapper.readValue(args, Map.class);
            String query = map.getOrDefault("query", "");
            // 先用 Embedding 搜索
            List<Map<String, Object>> books = searchViaEmbedding(query);
            if (books.isEmpty()) {
                books = searchViaKeyword(query);
            }

            List<Map<String, Object>> result = new ArrayList<>();
            for (Map<String, Object> b : books) {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("bookId", b.get("bookId"));
                item.put("name", b.get("name"));
                item.put("author", b.get("author"));
                item.put("className", b.get("className"));
                result.add(item);
            }
            Map<String, Object> resp = new HashMap<>();
            resp.put("books", result);
            resp.put("total", result.size());
            return objectMapper.writeValueAsString(resp);
        }

        private String executeBorrow(String args) throws Exception {
            Map<String, String> map = objectMapper.readValue(args, Map.class);
            String bookName = map.getOrDefault("bookName", "");
            Book book = findBookByName(bookName);
            if (book == null) {
                return "{\"success\": false, \"error\": \"没有找到《" + bookName + "》这本书\"}";
            }
            // 借书逻辑需要调用 lendService，但 AiService 没有注入
            // 返回信息让 Controller 执行，或者这里通过 ApplicationContext 拿
            // 直接返回图书信息，由调用方决定
            Map<String, Object> resp = new LinkedHashMap<>();
            resp.put("action", "borrow");
            resp.put("bookId", book.getBookId());
            resp.put("bookName", book.getName());
            resp.put("readerId", readerId);
            return objectMapper.writeValueAsString(resp);
        }

        private String executeReturn(String args) throws Exception {
            Map<String, String> map = objectMapper.readValue(args, Map.class);
            String bookName = map.getOrDefault("bookName", "");
            Book book = findBookByName(bookName);
            if (book == null) {
                return "{\"success\": false, \"error\": \"没有找到《" + bookName + "》这本书\"}";
            }
            Map<String, Object> resp = new LinkedHashMap<>();
            resp.put("action", "return");
            resp.put("bookId", book.getBookId());
            resp.put("bookName", book.getName());
            resp.put("readerId", readerId);
            return objectMapper.writeValueAsString(resp);
        }

        private String executeListMyBooks() throws Exception {
            // 同样在 AiService 中没有 lendService
            // 返回 action 让 Controller 处理
            return "{\"action\": \"listMyBorrowedBooks\", \"readerId\": " + readerId + "}";
        }
    }

    private final ObjectMapper objectMapper = new ObjectMapper();

    // ============================================================
    // 查找图书
    // ============================================================

    private Book findBookByName(String bookName) {
        if (bookName == null || bookName.trim().isEmpty()) return null;
        for (Book book : bookDao.getAllBooks()) {
            if (book.getName().equals(bookName.trim())) return book;
        }
        for (Book book : bookDao.getAllBooks()) {
            if (book.getName().contains(bookName) || bookName.contains(book.getName())) {
                return book;
            }
        }
        return null;
    }

    private List<Map<String, Object>> searchViaEmbedding(String query) {
        if (!embeddingUtil.isConfigured() || !embeddingService.isInitialized()) {
            return new ArrayList<>();
        }
        return embeddingService.searchByVector(query, 10);
    }

    private List<Map<String, Object>> searchViaKeyword(String query) {
        List<Map<String, Object>> result = new ArrayList<>();
        if (bookDao.matchBook(query) > 0) {
            for (Book book : bookDao.queryBook(query)) {
                Map<String, Object> item = new HashMap<>();
                item.put("bookId", book.getBookId());
                item.put("name", book.getName());
                item.put("author", book.getAuthor());
                item.put("className", book.getClassName());
                item.put("score", 0.85);
                result.add(item);
            }
        }
        return result;
    }

    // ============================================================
    // 工具定义辅助方法
    // ============================================================

    private Map<String, Object> toolSpec(String name, String description, Map<String, Object> parameters) {
        Map<String, Object> func = new LinkedHashMap<>();
        func.put("name", name);
        func.put("description", description);
        func.put("parameters", parameters);

        Map<String, Object> tool = new LinkedHashMap<>();
        tool.put("type", "function");
        tool.put("function", func);
        return tool;
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) {
            m.put((String) kv[i], kv[i + 1]);
        }
        return m;
    }

    private List<String> listOf(String... items) {
        return Arrays.asList(items);
    }
}
