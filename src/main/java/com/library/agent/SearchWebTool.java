/**
 * 作用：网络搜索图书信息工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.util.WebSearchUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class SearchWebTool implements AgentTool {

    @Autowired
    private WebSearchUtil webSearchUtil;

    @Override
    public String getName() { return "searchWeb"; }

    @Override
    public String getDescription() {
        return "搜索网络获取准确的图书信息（ISBN、作者、出版社、出版年份等）。"
             + "当你需要查询某本书的详细信息时使用。"
             + "例如：用户说'建议购红楼梦'，你应该先调用 searchWeb('红楼梦') 获取该书准确信息，"
             + "再将查到的作者、出版社、ISBN 等信息填入 suggestPurchase。";
    }

    @Override
    public Map<String, Object> getParameters() {
        Map<String, Object> props = new LinkedHashMap<>();
        props.put("query", mapOf("type", "string", "description", "搜索关键词，如'红楼梦 作者 ISBN 出版社'或'三体 刘慈欣 ISBN'"));
        Map<String, Object> params = new LinkedHashMap<>();
        params.put("type", "object");
        params.put("properties", props);
        params.put("required", listOf("query"));
        return params;
    }

    @Override
    public String execute(String argsJson, long readerId) throws Exception {
        ObjectMapper objectMapper = new ObjectMapper();
        Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
        String query = args.getOrDefault("query", "");
        if (query.isEmpty()) return "{\"success\": false, \"error\": \"搜索词不能为空\"}";
        String result = webSearchUtil.searchBook(query);
        return result != null ? result : "{\"success\": false, \"error\": \"未找到相关图书信息\"}";
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
