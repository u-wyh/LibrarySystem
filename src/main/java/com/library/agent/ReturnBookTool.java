/**
 * 作用：归还图书工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.bean.Book;
import com.library.service.BookService;
import com.library.service.LendService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class ReturnBookTool implements AgentTool {

    @Autowired
    private BookService bookService;

    @Autowired
    private LendService lendService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public String getName() { return "returnBook"; }

    @Override
    public String getDescription() {
        return "为当前登录读者归还指定图书。当用户说'还XXX'、'归还'时调用。需要先查 bookId。";
    }

    @Override
    public Map<String, Object> getParameters() {
        Map<String, Object> props = new LinkedHashMap<>();
        props.put("bookName", mapOf("type", "string", "description", "要归还的图书名称"));
        Map<String, Object> params = new LinkedHashMap<>();
        params.put("type", "object");
        params.put("properties", props);
        params.put("required", listOf("bookName"));
        return params;
    }

    @Override
    public String execute(String argsJson, long readerId) throws Exception {
        Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
        String bookName = args.getOrDefault("bookName", "");
        Book book = findBookByName(bookName);
        if (book == null) return "{\"success\": false, \"error\": \"没有找到《" + bookName + "》\"}";
        try {
            if (lendService.returnBook(book.getBookId(), readerId)) {
                return "{\"success\": true, \"bookId\": " + book.getBookId()
                     + ", \"bookName\": \"" + book.getName() + "\"}";
            }
            return "{\"success\": false, \"error\": \"该书不在你的借阅中\"}";
        } catch (Exception e) {
            return "{\"success\": false, \"error\": \"" + e.getMessage().replace("\"", "'") + "\"}";
        }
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

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
