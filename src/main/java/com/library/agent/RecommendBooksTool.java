/**
 * 作用：个性化图书推荐工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.service.RecommendationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class RecommendBooksTool implements AgentTool {

    @Autowired
    private RecommendationService recommendationService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public String getName() { return "recommendBooks"; }

    @Override
    public String getDescription() {
        return "为当前登录读者生成个性化图书推荐。当用户说'推荐几本书'、'有什么推荐'、'推荐给我'、'我想看点什么'时调用。"
             + "会根据读者的借阅历史、收藏、评分等行为数据，结合图书分类和智能分析，推荐最合适的图书。"
             + "无需参数，自动获取当前读者的个性化推荐。";
    }

    @Override
    public Map<String, Object> getParameters() {
        Map<String, Object> props = new LinkedHashMap<>();
        props.put("dummy", mapOf("type", "string", "description", "占位"));
        Map<String, Object> params = new LinkedHashMap<>();
        params.put("type", "object");
        params.put("properties", props);
        params.put("required", listOf());
        return params;
    }

    @Override
    public String execute(String argsJson, long readerId) throws Exception {
        List<Map<String, Object>> recs = recommendationService.getPersonalized(readerId, 8);
        Map<String, Object> resp = new HashMap<>();
        resp.put("success", true);
        resp.put("books", recs);
        resp.put("total", recs.size());
        resp.put("message", recs.isEmpty()
                ? "暂时没有足够的借阅数据来生成个性化推荐，试试多借几本书吧 📚"
                : "根据你的借阅和收藏记录，为你推荐以下图书 👇");
        return objectMapper.writeValueAsString(resp);
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
