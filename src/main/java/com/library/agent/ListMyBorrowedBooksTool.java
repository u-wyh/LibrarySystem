/**
 * 作用：查看当前读者已借阅未归还的图书列表工具。
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.bean.Lend;
import com.library.service.LendService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class ListMyBorrowedBooksTool implements AgentTool {

    @Autowired
    private LendService lendService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public String getName() { return "listMyBorrowedBooks"; }

    @Override
    public String getDescription() {
        return "查看当前读者已借阅未归还的图书列表。当用户说'我借了哪些书'、'我的借阅'、'查借阅'时调用。无需参数。";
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
        ArrayList<Lend> lends = lendService.myLendList(readerId);
        List<Map<String, Object>> activeList = new ArrayList<>();
        for (Lend lend : lends) {
            if (lend.getBackDate() == null) {
                Map<String, Object> item = new HashMap<>();
                item.put("bookName", lend.getBookName());
                item.put("lendDate", lend.getLendDate() != null ? lend.getLendDate().toString() : "");
                activeList.add(item);
            }
        }
        Map<String, Object> resp = new HashMap<>();
        resp.put("success", true);
        resp.put("books", activeList);
        resp.put("total", activeList.size());
        return objectMapper.writeValueAsString(resp);
    }

    private Map<String, Object> mapOf(Object... kv) {
        Map<String, Object> m = new LinkedHashMap<>();
        for (int i = 0; i < kv.length; i += 2) m.put((String) kv[i], kv[i + 1]);
        return m;
    }

    private List<String> listOf(String... items) { return Arrays.asList(items); }
}
