/**
 * 作用：搜索图书馆馆藏图书工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.service.EmbeddingService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class SearchBooksTool implements AgentTool {

    @Autowired
    private EmbeddingService embeddingService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public String getName() { return "searchBooks"; }

    @Override
    public String getDescription() {
        return "搜索图书馆中的图书。只有当读者明确想要找书、搜书、查有哪些书时调用。"
             + "如果读者问的是某本书的故事内容、作者介绍等知识性问题，不要调用此工具，直接回答即可。";
    }

    @Override
    public Map<String, Object> getParameters() {
        Map<String, Object> props = new LinkedHashMap<>();
        props.put("query", mapOf("type", "string", "description", "搜索关键词，如'操作系统'、'TCP/IP'、'人工智能入门'"));
        Map<String, Object> params = new LinkedHashMap<>();
        params.put("type", "object");
        params.put("properties", props);
        params.put("required", listOf("query"));
        return params;
    }

    @Override
    public String execute(String argsJson, long readerId) throws Exception {
        Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
        String query = args.getOrDefault("query", "");
        List<Map<String, Object>> books = embeddingService.searchByVector(query, 10);
        if (books.isEmpty()) {
            books = new ArrayList<>();
        }
        Map<String, Object> resp = new HashMap<>();
        resp.put("success", true);
        resp.put("books", books);
        resp.put("total", books.size());
        return objectMapper.writeValueAsString(resp);
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
