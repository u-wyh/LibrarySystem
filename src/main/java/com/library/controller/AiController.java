/**
 * 作用：AI 功能控制器，提供 AI 阅读助手、智能语义搜索和 AI 自动借书接口。
 */
package com.library.controller;

import com.library.bean.Book;
import com.library.bean.Lend;
import com.library.bean.ReaderCard;
import com.library.service.AiService;
import com.library.service.BookService;
import com.library.service.EmbeddingService;
import com.library.service.LendService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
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

    @RequestMapping("/chat.html")
    public ModelAndView chatPage(HttpSession session) {
        if (session.getAttribute("readercard") == null && session.getAttribute("admin") == null) {
            return new ModelAndView("redirect:/login.html");
        }
        return new ModelAndView("reader_ai_chat");
    }

    /**
     * AI 对话入口：理解意图，自动执行借书/还书，返回结果。
     */
    @RequestMapping(value = "/ai/chat", method = {RequestMethod.POST, RequestMethod.GET})
    @ResponseBody
    public Map<String, Object> chat(@RequestParam("message") String message, HttpSession session) {
        if (message == null || message.trim().isEmpty()) {
            return error("请输入你的阅读需求");
        }

        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            return error("请先登录");
        }

        // 1. AI 理解意图
        Map<String, Object> result = aiService.aiChat(message);
        String intent = (String) result.get("intent");

        // 2. 如果是借书意图且指定了书名 → 自动执行借书
        if ("borrow".equals(intent)) {
            @SuppressWarnings("unchecked")
            Map<String, Object> target = (Map<String, Object>) result.get("targetBook");
            if (target != null) {
                long bookId = ((Number) target.get("bookId")).longValue();
                String bookName = (String) target.get("bookName");
                Map<String, Object> borrowResult = doBorrow(bookId, readerCard, bookName);
                // 用借书结果替换回复
                result.put("reply", borrowResult.get("message"));
                result.put("borrowSuccess", borrowResult.get("success"));
            }
            return result;
        }

        // 3. 如果是还书意图且指定了书名 → 自动执行还书
        if ("return".equals(intent)) {
            @SuppressWarnings("unchecked")
            Map<String, Object> target = (Map<String, Object>) result.get("targetBook");
            if (target != null) {
                long bookId = ((Number) target.get("bookId")).longValue();
                String bookName = (String) target.get("bookName");
                Map<String, Object> returnResult = doReturn(bookId, readerCard, bookName);
                result.put("reply", returnResult.get("message"));
                result.put("returnSuccess", returnResult.get("success"));
            }
            return result;
        }

        // 4. 搜索意图 → 标记每本书是否已借出
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> books = (List<Map<String, Object>>) result.get("books");
        if (books == null) books = new ArrayList<>();

        long readerId = readerCard.getReaderId();
        for (Map<String, Object> book : books) {
            long bookId = ((Number) book.get("bookId")).longValue();
            Lend activeLend = lendService.getActiveLend(bookId, readerId);
            book.put("isBorrowed", activeLend != null);
        }
        result.put("books", books);
        result.put("success", true);

        return result;
    }

    /**
     * 后端直接执行借书。
     */
    private Map<String, Object> doBorrow(long bookId, ReaderCard readerCard, String bookName) {
        Map<String, Object> result = new HashMap<>();
        long readerId = readerCard.getReaderId();
        try {
            if (lendService.lendBook(bookId, readerId)) {
                result.put("success", true);
                result.put("message", "✅《" + bookName + "》借阅成功！请在「我的借阅」中查看，记得按时归还哦 📚");
            } else {
                result.put("success", false);
                result.put("message", "😅《" + bookName + "》借阅失败，可能是库存不足或已借满");
            }
        } catch (IllegalStateException e) {
            result.put("success", false);
            result.put("message", "😅 " + e.getMessage());
        }
        return result;
    }

    /**
     * 后端直接执行还书。
     */
    private Map<String, Object> doReturn(long bookId, ReaderCard readerCard, String bookName) {
        Map<String, Object> result = new HashMap<>();
        long readerId = readerCard.getReaderId();
        try {
            if (lendService.returnBook(bookId, readerId)) {
                result.put("success", true);
                result.put("message", "✅《" + bookName + "》已成功归还！欢迎随时再来借阅 📚");
            } else {
                result.put("success", false);
                result.put("message", "😅《" + bookName + "》归还失败，请确认你是否借阅了此书");
            }
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "😅 " + e.getMessage());
        }
        return result;
    }

    @RequestMapping(value = "/ai/borrow", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> borrow(@RequestParam("bookId") long bookId,
                                       HttpSession session) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) return error("请先登录");
        Book book = bookService.getBook(bookId);
        String bookName = book != null ? book.getName() : "未知图书";
        return doBorrow(bookId, readerCard, bookName);
    }

    @RequestMapping("/ai/myLends")
    @ResponseBody
    public Map<String, Object> myLends(HttpSession session) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) return error("请先登录");

        long readerId = readerCard.getReaderId();
        ArrayList<Lend> lends = lendService.myLendList(readerId);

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

        if (activeList.isEmpty()) {
            result.put("books", new ArrayList<>());
            String[] noBookReplies = {
                    "你目前没有未归还的图书哦，去借几本看看吧 📚",
                    "没有要还的书呢～要不要去图书馆逛逛？",
                    "目前你手上一本借的书都没有，清清爽爽！"
            };
            result.put("reply", noBookReplies[new Random().nextInt(noBookReplies.length)]);
        } else {
            result.put("books", activeList);
            String[] hasBookReplies = {
                    "你目前借了 %d 本书，说归还XXX我就帮你还 😊",
                    "查到你有 %d 本未归还的图书 👇",
                    "你现在手上有 %d 本书在借阅中～"
            };
            result.put("reply", String.format(
                    hasBookReplies[new Random().nextInt(hasBookReplies.length)], activeList.size()));
        }
        return result;
    }

    @RequestMapping(value = "/ai/return", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> returnBook(@RequestParam("bookId") long bookId,
                                           HttpSession session) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) return error("请先登录");
        Book book = bookService.getBook(bookId);
        String bookName = book != null ? book.getName() : "未知图书";
        return doReturn(bookId, readerCard, bookName);
    }

    @RequestMapping("/ai/search")
    @ResponseBody
    public Map<String, Object> search(@RequestParam("q") String query,
                                      @RequestParam(value = "limit", defaultValue = "20") int limit) {
        if (query == null || query.trim().isEmpty()) return error("请输入搜索关键词");

        List<Map<String, Object>> books = aiService.smartSearch(query, limit);
        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("query", query);
        result.put("books", books != null ? books : new ArrayList<>());
        result.put("total", books != null ? books.size() : 0);
        return result;
    }

    @RequestMapping("/ai/initEmbedding")
    @ResponseBody
    public Map<String, Object> initEmbedding() {
        Map<String, Object> result = new HashMap<>();
        int count = embeddingService.initAllEmbeddings();
        result.put("success", true);
        result.put("generated", count);
        result.put("message", "已为 " + count + " 本图书生成向量");
        return result;
    }

    private Map<String, Object> error(String msg) {
        Map<String, Object> err = new HashMap<>();
        err.put("success", false);
        err.put("error", msg);
        return err;
    }
}
