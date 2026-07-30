/**
 * 作用：图书荐购提交工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.service.PurchaseService;
import com.library.util.WebSearchUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class SuggestPurchaseTool implements AgentTool {

    @Autowired
    private PurchaseService purchaseService;

    @Autowired
    private WebSearchUtil webSearchUtil;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public String getName() { return "suggestPurchase"; }

    @Override
    public String getDescription() {
        return "向图书馆提交图书荐购/采购建议。\n"
             + "🚨 **重要：调用此工具前，如果ISBN、作者、出版社都为空，会尝试自动网络搜索补全信息！**\n"
             + "读者说'建议购买成绩修老师的数学分析'时，书名='数学分析'，作者='成绩修'，不要整句当书名。";
    }

    @Override
    public Map<String, Object> getParameters() {
        Map<String, Object> props = new LinkedHashMap<>();
        props.put("bookName", mapOf("type", "string", "description", "荐购的图书名称（必填）"));
        props.put("isbn", mapOf("type", "string", "description", "图书ISBN号（可选，尽量补充）"));
        props.put("author", mapOf("type", "string", "description", "作者（可选，尽量补充）"));
        props.put("publisher", mapOf("type", "string", "description", "出版社（可选，尽量补充）"));
        props.put("reason", mapOf("type", "string", "description", "荐购原因（可选，用户没有说明原因时可填空字符串）"));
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
        String isbn = args.getOrDefault("isbn", "");
        String author = args.getOrDefault("author", "");
        String publisher = args.getOrDefault("publisher", "");
        String reason = args.getOrDefault("reason", "");
        if (bookName.isEmpty()) {
            return "{\"success\": false, \"error\": \"书名不能为空\"}";
        }

        // 自动搜索补全：只要 isbn 为空，就尝试搜索补全
        boolean infoMissing = isbn.isEmpty();
        if (infoMissing || author.isEmpty() || publisher.isEmpty()) {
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
                            if (!pubYear.isEmpty()) reason = "读者荐购（" + pubYear + "年出版）";
                        }
                    }
                }
            } catch (Exception e) {
                System.err.println("[SuggestPurchaseTool] 搜索异常: " + e.getMessage());
            }
        }

        boolean ok = purchaseService.submit(readerId, bookName, isbn, author, publisher, reason);
        Map<String, Object> resp = new HashMap<>();
        resp.put("success", ok);
        resp.put("bookName", bookName);
        resp.put("author", author);
        resp.put("publisher", publisher);
        resp.put("isbn", isbn);
        resp.put("reason", reason);
        resp.put("message", ok ? "荐购申请已提交，等待馆员处理" : "提交失败，请至少填写书名，并填写作者或推荐理由");
        if (infoMissing) resp.put("debug", "已尝试搜索自动补全信息");
        return objectMapper.writeValueAsString(resp);
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
