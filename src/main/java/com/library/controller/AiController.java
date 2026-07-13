/**
 * 作用：AI 功能控制器，提供 AI 阅读助手和智能语义搜索接口。
 */
package com.library.controller;

import com.library.service.AiService;
import com.library.service.EmbeddingService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpSession;
import javax.servlet.http.HttpServletRequest;
import java.util.*;

@Controller
public class AiController {

    @Autowired
    private AiService aiService;

    @Autowired
    private EmbeddingService embeddingService;

    // ============================================================
    // AI 阅读助手页面
    // ============================================================

    /**
     * 打开 AI 阅读助手页面。
     */
    @RequestMapping("/chat.html")
    public ModelAndView chatPage(HttpSession session) {
        if (session.getAttribute("readercard") == null && session.getAttribute("admin") == null) {
            return new ModelAndView("redirect:/login.html");
        }
        return new ModelAndView("reader_ai_chat");
    }

    /**
     * AI 阅读助手：接收读者输入（POST 和 GET 都支持），返回匹配图书。
     * GET 方式用于浏览器地址栏调试：/ai/chat?message=操作系统
     */
    @RequestMapping(value = "/ai/chat", method = {RequestMethod.POST, RequestMethod.GET})
    @ResponseBody
    public Map<String, Object> chat(@RequestParam("message") String message) {
        Map<String, Object> result = new HashMap<>();

        if (message == null || message.trim().isEmpty()) {
            result.put("success", false);
            result.put("error", "请输入你的阅读需求");
            return result;
        }

        List<Map<String, Object>> books = aiService.aiChat(message);

        result.put("success", true);
        result.put("message", message);

        if (books.isEmpty()) {
            result.put("books", new ArrayList<>());
            result.put("hint", "暂未找到匹配的图书，请换个说法试试");
        } else {
            result.put("books", books);
            result.put("hint", "为你找到 " + books.size() + " 本相关图书");
        }

        return result;
    }

    // ============================================================
    // 智能语义搜索
    // ============================================================

    /**
     * 智能语义搜索：返回 JSON 结果（供 AJAX 调用）。
     */
    @RequestMapping("/ai/search")
    @ResponseBody
    public Map<String, Object> search(@RequestParam("q") String query,
                                      @RequestParam(value = "limit", defaultValue = "20") int limit) {
        Map<String, Object> result = new HashMap<>();

        if (query == null || query.trim().isEmpty()) {
            result.put("success", false);
            result.put("error", "请输入搜索关键词");
            return result;
        }

        List<Map<String, Object>> books = aiService.smartSearch(query, limit);

        result.put("success", true);
        result.put("query", query);

        if (books.isEmpty()) {
            result.put("books", new ArrayList<>());
            result.put("total", 0);
        } else {
            result.put("books", books);
            result.put("total", books.size());
        }

        return result;
    }

    // ============================================================
    // 向量初始化（管理员用）
    // ============================================================

    /**
     * 手动触发向量初始化（管理员专用）。
     */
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
}
