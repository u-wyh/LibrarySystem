/**
 * 作用：查看我的收藏列表工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.bean.Favorite;
import com.library.service.FavoriteService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class ListMyFavoritesTool implements AgentTool {

    @Autowired
    private FavoriteService favoriteService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public String getName() { return "listMyFavorites"; }

    @Override
    public String getDescription() {
        return "查看当前读者已收藏的图书列表。当用户说'我的收藏'、'收藏了哪些书'、'查看收藏'时调用。无需参数。";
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
        Map<String, Object> resp = new HashMap<>();
        resp.put("success", true);
        resp.put("books", favList);
        resp.put("total", favList.size());
        return objectMapper.writeValueAsString(resp);
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
