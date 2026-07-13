/**
 * 作用：AI 服务，封装 AI 阅读助手和智能语义搜索的业务逻辑。
 *      含三层降级：Embedding 检索 → LLM 关键词 + SQL LIKE → 普通 SQL LIKE。
 */
package com.library.service;

import com.library.bean.Book;
import com.library.dao.BookDao;
import com.library.util.AiClientUtil;
import com.library.util.EmbeddingUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
public class AiService {

    @Autowired
    private AiClientUtil aiClient;

    @Autowired
    private EmbeddingUtil embeddingUtil;

    @Autowired
    private EmbeddingService embeddingService;

    @Autowired
    private BookDao bookDao;

    // ============================================================
    // 功能 11：AI 阅读助手
    // ============================================================

    /**
     * AI 阅读助手：读者输入自然语言需求，返回匹配图书。
     * 降级链：LLM 关键词提取 → SQL LIKE 搜索 → 兜底提示
     *
     * @param message 读者输入（如"我想学习操作系统"）
     * @return 图书列表（每本含推荐理由）
     */
    public List<Map<String, Object>> aiChat(String message) {
        // 尝试从 LLM 提取关键词
        List<String> keywords = extractKeywords(message);

        if (keywords.isEmpty()) {
            // LLM 不可用时，用规则提取关键词降级
            keywords = extractKeywordsByRule(message);
        }

        if (keywords.isEmpty()) {
            // 实在提不出来，直接原词搜索（命中率很低但作为兜底）
            return searchBooksByKeywords(Collections.singletonList(message), "AI阅读助手");
        }

        return searchBooksByKeywords(keywords, generateReason(keywords));
    }

    /**
     * 不用 LLM，用规则从中文查询中提取核心关键词。
     * 覆盖常见表达：我想学习XXX、推荐XXX、有没有XXX、XXX方面的书 等。
     */
    private List<String> extractKeywordsByRule(String message) {
        if (message == null || message.trim().isEmpty()) {
            return new ArrayList<>();
        }
        String text = message.trim();

        // 1. 按标点切分，取最长的一段（通常包含核心主题）
        String[] segments = text.split("[，,。.！!？?；;]");
        String mainPart = "";
        for (String seg : segments) {
            if (seg.length() > mainPart.length()) {
                mainPart = seg;
            }
        }
        if (mainPart.isEmpty()) mainPart = text;

        // 2. 去掉常见的前缀/后缀
        String[] prefixes = {
            "我想学习", "我想学", "我想看", "我想读", "我想了解",
            "我要学习", "我要学", "我要看", "我要读",
            "帮我找", "帮我推荐", "帮我找找",
            "推荐", "有没有", "求推荐",
            "有没有关于", "找一下", "找一本",
            "给我推荐", "给我找"
        };
        String[] suffixes = {
            "方面的书", "方面的书籍", "方面的图书",
            "的书", "的书籍", "的图书",
            "相关书籍", "相关图书", "相关内容",
            "入门书籍", "入门书", "入门",
            "经典教材", "经典书籍",
            "有什么推荐", "有什么书"
        };

        String cleaned = mainPart;
        for (String p : prefixes) {
            if (cleaned.startsWith(p)) {
                cleaned = cleaned.substring(p.length()).trim();
                break;
            }
        }
        for (String s : suffixes) {
            if (cleaned.endsWith(s)) {
                cleaned = cleaned.substring(0, cleaned.length() - s.length()).trim();
                break;
            }
        }

        // 3. 如果提取后为空，回退到原句
        if (cleaned.isEmpty()) {
            cleaned = mainPart;
        }

        // 4. 按空格/逗号切分得到多个词
        List<String> result = new ArrayList<>();
        String[] words = cleaned.split("[\\s,，、]");
        for (String w : words) {
            w = w.trim();
            if (!w.isEmpty() && w.length() >= 2) {
                result.add(w);
            }
        }

        // 如果切分后太多词（超过3个），只取前2个
        if (result.size() > 3) {
            result = result.subList(0, 2);
        }

        // 如果结果为空，用清洗后的整句
        if (result.isEmpty() && !cleaned.isEmpty()) {
            result.add(cleaned);
        }

        return result;
    }

    /**
     * 调 LLM 从用户输入中提取搜索关键词。
     * 失败时返回空列表，上层降级。
     */
    private List<String> extractKeywords(String userMessage) {
        if (!aiClient.isConfigured()) {
            // API Key 未配置，返回空让上层降级
            System.out.println("[AiService] LLM 未配置，跳过关键词提取");
            return new ArrayList<>();
        }

        String systemPrompt = "你是一个图书搜索助手。请从用户的阅读需求中提取 1-3 个关键词，"
                + "用于在图书馆系统中搜索图书。"
                + "只返回 JSON 格式，不要多余文字：{\"keywords\": [\"关键词1\", \"关键词2\"]}";

        String reply = aiClient.chat(systemPrompt, userMessage);

        if (reply == null) {
            return new ArrayList<>();
        }

        try {
            // 提取 JSON
            int start = reply.indexOf('{');
            int end = reply.lastIndexOf('}');
            if (start >= 0 && end > start) {
                String json = reply.substring(start, end + 1);
                @SuppressWarnings("unchecked")
                Map<String, Object> map = new com.fasterxml.jackson.databind.ObjectMapper().readValue(json, Map.class);
                @SuppressWarnings("unchecked")
                List<String> keywords = (List<String>) map.get("keywords");
                if (keywords != null && !keywords.isEmpty()) {
                    return keywords.stream()
                            .filter(k -> k != null && !k.trim().isEmpty())
                            .map(String::trim)
                            .collect(Collectors.toList());
                }
            }
        } catch (Exception e) {
            System.err.println("[AiService] 解析关键词 JSON 失败: " + e.getMessage());
        }

        return new ArrayList<>();
    }

    /**
     * 用关键词多字段模糊搜索图书（书名 + 简介 + 作者）。
     */
    private List<Map<String, Object>> searchBooksByKeywords(List<String> keywords, String reason) {
        Set<Long> seenBookIds = new LinkedHashSet<>();
        List<Book> matchedBooks = new ArrayList<>();

        for (String keyword : keywords) {
            if (bookDao.matchBook(keyword) > 0) {
                for (Book book : bookDao.queryBook(keyword)) {
                    if (!seenBookIds.contains(book.getBookId())) {
                        seenBookIds.add(book.getBookId());
                        matchedBooks.add(book);
                    }
                }
            }
        }

        // 按 book_id 保持稳定顺序
        List<Map<String, Object>> result = new ArrayList<>();
        for (Book book : matchedBooks) {
            Map<String, Object> item = new HashMap<>();
            item.put("bookId", book.getBookId());
            item.put("name", book.getName());
            item.put("author", book.getAuthor());
            item.put("publish", book.getPublish());
            item.put("className", book.getClassName());
            item.put("introduction", book.getIntroduction() != null
                    ? book.getIntroduction().length() > 100
                    ? book.getIntroduction().substring(0, 100) + "..."
                    : book.getIntroduction()
                    : "");
            item.put("reason", generateReasonForBook(book, keywords));
            result.add(item);
        }

        // 最多返回 20 条
        return result.size() > 20 ? result.subList(0, 20) : result;
    }

    /**
     * 生成通用推荐理由。
     */
    private String generateReason(List<String> keywords) {
        if (keywords.isEmpty()) {
            return "AI阅读助手推荐";
        }
        return "根据你的需求（" + String.join("、", keywords) + "）推荐以下图书";
    }

    /**
     * 为单本图书生成个性化推荐理由。
     */
    private String generateReasonForBook(Book book, List<String> keywords) {
        if (book.getClassName() != null && !keywords.isEmpty()) {
            for (String kw : keywords) {
                if (book.getClassName().contains(kw) || kw.contains(book.getClassName())) {
                    return "本书属于「" + book.getClassName() + "」分类，与你的学习需求匹配";
                }
            }
        }
        if (book.getIntroduction() != null && !keywords.isEmpty()) {
            for (String kw : keywords) {
                if (book.getIntroduction().contains(kw)) {
                    return "本书简介与你的需求相关";
                }
            }
        }
        return "AI阅读助手推荐";
    }

    // ============================================================
    // 功能 7：智能语义搜索
    // ============================================================

    /**
     * 智能语义搜索。
     * 降级链：Embedding 向量检索 → LLM 关键词 + SQL LIKE → 普通 SQL LIKE
     *
     * @param query 用户输入（如"人工智能入门书籍"）
     * @param limit 返回数量
     * @return 按相关度排序的图书列表
     */
    public List<Map<String, Object>> smartSearch(String query, int limit) {
        // 第一层：Embedding 向量检索
        if (embeddingUtil.isConfigured() && embeddingService.isInitialized()) {
            List<Map<String, Object>> vectorResults = embeddingService.searchByVector(query, limit);
            if (!vectorResults.isEmpty()) {
                return vectorResults;
            }
        }

        // 第二层：LLM 关键词提取 + SQL LIKE
        if (aiClient.isConfigured()) {
            List<String> keywords = extractKeywords(query);
            if (!keywords.isEmpty()) {
                List<Map<String, Object>> kwResults = searchBooksByKeywords(keywords, "智能搜索推荐");
                if (!kwResults.isEmpty()) {
                    return kwResults.size() > limit ? kwResults.subList(0, limit) : kwResults;
                }
            }
        }

        // 第三层：兜底，直接原词 SQL LIKE
        List<Map<String, Object>> fallback = new ArrayList<>();
        if (bookDao.matchBook(query) > 0) {
            for (Book book : bookDao.queryBook(query)) {
                Map<String, Object> item = new HashMap<>();
                item.put("bookId", book.getBookId());
                item.put("name", book.getName());
                item.put("author", book.getAuthor());
                item.put("publish", book.getPublish());
                item.put("className", book.getClassName());
                item.put("introduction", book.getIntroduction());
                item.put("score", 0.0);
                fallback.add(item);
            }
        }
        return fallback.size() > limit ? fallback.subList(0, limit) : fallback;
    }
}
