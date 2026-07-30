/**
 * 作用：获取网页详细内容工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.util.WebSearchUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class FetchWebPageTool implements AgentTool {

    @Autowired
    private WebSearchUtil webSearchUtil;

    @Override
    public String getName() { return "fetchWebPage"; }

    @Override
    public String getDescription() {
        return "获取指定 URL 的网页文本内容。当你想从豆瓣、百度百科等网站获取详细的图书介绍、目录、书评时使用。"
             + "通常在 searchWeb 返回的图书信息不够详细时，你可以从结果中提取 URL 再调用此工具获取更详细内容。";
    }

    @Override
    public Map<String, Object> getParameters() {
        Map<String, Object> props = new LinkedHashMap<>();
        props.put("url", mapOf("type", "string", "description", "要获取的完整网页 URL，如 https://book.douban.com/subject/1007305/"));
        Map<String, Object> params = new LinkedHashMap<>();
        params.put("type", "object");
        params.put("properties", props);
        params.put("required", listOf("url"));
        return params;
    }

    @Override
    public String execute(String argsJson, long readerId) throws Exception {
        ObjectMapper objectMapper = new ObjectMapper();
        Map<String, String> args = objectMapper.readValue(argsJson, Map.class);
        String url = args.getOrDefault("url", "");
        if (url.isEmpty()) return "{\"success\": false, \"error\": \"URL 不能为空\"}";
        String result = webSearchUtil.fetchUrl(url);
        return result != null ? result : "{\"success\": false, \"error\": \"获取页面内容失败\"}";
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
