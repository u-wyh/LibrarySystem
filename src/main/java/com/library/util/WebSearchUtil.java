/**
 * 作用：网络搜索工具，从豆瓣读书搜索图书信息（国内可访问）。
 *       支持搜索图书信息（作者、出版社、ISBN）和获取网页内容。
 *       AI 助手在荐购前自动调用此工具获取准确的图书信息。
 */
package com.library.util;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Component;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class WebSearchUtil {

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 搜索图书信息。优先使用豆瓣读书搜索，兜底使用 OpenLibrary。
     * 返回结构化 JSON：{"source":"...", "total":N, "books":[{title,author,publisher,isbn,publishYear}, ...]}
     */
    public String searchBook(String query) {
        if (query == null || query.trim().isEmpty()) {
            return "{\"error\": \"查询词不能为空\"}";
        }
        String q = query.trim();

        // 1. 优先豆瓣搜索（国内可访问，中文图书数据全）
        String result = searchDouban(q);
        if (result != null) return result;

        // 2. 兜底 OpenLibrary（对英文图书支持好）
        result = searchOpenLibrary(q);
        if (result != null) return result;

        return "{\"error\": \"未找到相关图书信息\"}";
    }

    // ============================================================
    // 豆瓣搜索（解析 window.__DATA__）
    // ============================================================

    /**
     * 通过豆瓣读书搜索页面获取图书信息。
     * 搜索页 HTML 中包含 window.__DATA__ JSON，解析其中 items 数组获取图书信息。
     * 若搜索结果只有一个，额外抓取详情页获取 ISBN。
     */
    @SuppressWarnings("unchecked")
    private String searchDouban(String query) {
        try {
            String encoded = URLEncoder.encode(query, "UTF-8");
            String urlStr = "https://search.douban.com/book/subject_search?search_text=" + encoded;
            String html = doGet(urlStr);
            if (html == null || html.isEmpty()) return null;

            // 提取 window.__DATA__ = {...};
            Pattern dataPattern = Pattern.compile("window\\.__DATA__\\s*=\\s*(\\{.*?\\});", Pattern.DOTALL);
            Matcher matcher = dataPattern.matcher(html);
            if (!matcher.find()) return null;

            String jsonStr = matcher.group(1);
            Map<String, Object> data = objectMapper.readValue(jsonStr, Map.class);
            List<Map<String, Object>> items = (List<Map<String, Object>>) data.get("items");
            if (items == null || items.isEmpty()) return null;

            List<Map<String, Object>> results = new ArrayList<>();
            for (Map<String, Object> item : items) {
                Map<String, Object> book = new LinkedHashMap<>();
                book.put("title", item.getOrDefault("title", ""));

                // 解析 abstract 字段格式："作者 / 作者 / 出版社 / 年月 [ / 价格]"
                String abstractStr = (String) item.getOrDefault("abstract", "");
                parseDoubanAbstract(abstractStr, book);

                // 豆瓣 ID（可用于 fetchWebPage 获取更多详情）
                Object idObj = item.get("id");
                if (idObj != null) {
                    book.put("doubanId", idObj.toString());
                    book.put("doubanUrl", "https://book.douban.com/subject/" + idObj + "/");
                }

                results.add(book);
            }

            // 对第一条结果尝试获取 ISBN（从详情页快速抓取，超时短不影响主流程）
            if (!results.isEmpty() && results.get(0).get("isbn") == null) {
                String doubanUrl = (String) results.get(0).get("doubanUrl");
                if (doubanUrl != null) {
                    String isbn = fetchIsbnFast(doubanUrl);
                    if (isbn != null && !isbn.isEmpty()) {
                        results.get(0).put("isbn", isbn);
                    }
                }
            }

            Map<String, Object> result = new HashMap<>();
            result.put("source", "豆瓣读书");
            result.put("query", query);
            result.put("total", results.size());
            result.put("books", results);
            return objectMapper.writeValueAsString(result);

        } catch (Exception e) {
            System.err.println("[WebSearchUtil] 豆瓣搜索异常: " + e.getMessage());
            return null;
        }
    }

    /**
     * 解析豆瓣 abstract 字段，提取作者和出版社。
     * 格式示例（无价格）：
     *   "Abraham Silberschatz / Henry F. Korth / S. Sudarshan / 机械工业出版社 / 2021-6"
     * 格式示例（有价格）：
     *   "[美] Abraham Silberschatz / [美] Henry F.Korth / 机械工业出版社 / 2012-3 / 99.00元"
     * 结构：[作者...] / 出版社 / 年月 [ / 价格]
     */
    private void parseDoubanAbstract(String abstractStr, Map<String, Object> book) {
        if (abstractStr == null || abstractStr.isEmpty()) return;

        String[] parts = abstractStr.split("\\s*/\\s*");
        if (parts.length < 2) return;

        int len = parts.length;
        // 最后一段可能是价格（以"元"结尾）
        int yearIdx = len - 1; // 默认年份是最后一段
        if (parts[len - 1].matches(".*[0-9.]+元.*")) {
            yearIdx = len - 2; // 有价格，年份在倒数第二段
        }

        // 出版社在年份前一段
        int pubIdx = yearIdx - 1;

        // 作者 = 从开头到出版社之前的所有段（译者等也包含在内，取第一个为主作者）
        List<String> authorParts = new ArrayList<>();
        for (int i = 0; i < pubIdx; i++) {
            String name = parts[i].replaceAll("^\\[[美英法日德俄]\\]", "").trim();
            if (!name.isEmpty()) authorParts.add(name);
        }
        if (!authorParts.isEmpty()) {
            book.put("author", authorParts.get(0)); // 主要作者
        }

        // 出版社
        if (pubIdx >= 0 && pubIdx < len) {
            String publisher = parts[pubIdx].trim();
            if (!publisher.isEmpty()) {
                book.put("publisher", publisher);
            }
        }

        // 出版年份
        if (yearIdx >= 0 && yearIdx < len) {
            String yearStr = parts[yearIdx].trim();
            Matcher ym = Pattern.compile("(\\d{4})").matcher(yearStr);
            if (ym.find()) {
                book.put("publishYear", ym.group(1));
            }
        }
    }

    /**
     * 快速从豆瓣详情页提取 ISBN（使用缩短的超时，避免拖慢响应）。
     */
    private String fetchIsbnFast(String detailUrl) {
        HttpURLConnection conn = null;
        try {
            URL url = new URL(detailUrl);
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setRequestProperty("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36");
            conn.setRequestProperty("Accept", "text/html");
            conn.setConnectTimeout(4000);
            conn.setReadTimeout(4000);

            if (conn.getResponseCode() != 200) return null;

            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) sb.append(line).append("\n");
            }
            String html = sb.toString();

            // 先去除所有HTML标签，再查找ISBN
            String text = html.replaceAll("<[^>]+>", " ");
            Pattern isbnPattern = Pattern.compile("ISBN[：:]\\s*([\\dX]{10,})");
            Matcher m = isbnPattern.matcher(text);
            if (m.find()) {
                return m.group(1).trim();
            }
        } catch (Exception e) {
            System.err.println("[WebSearchUtil] 获取ISBN超时/失败: " + e.getMessage());
        } finally {
            if (conn != null) conn.disconnect();
        }
        return null;
    }

    // ============================================================
    // OpenLibrary 搜索（英文图书兜底）
    // ============================================================

    @SuppressWarnings("unchecked")
    private String searchOpenLibrary(String query) {
        try {
            String encoded = URLEncoder.encode(query, "UTF-8");
            String urlStr = "https://openlibrary.org/search.json?q=" + encoded + "&limit=5";
            String json = doGet(urlStr);
            if (json == null) return null;

            Map<String, Object> resp = objectMapper.readValue(json, Map.class);
            List<Map<String, Object>> docs = (List<Map<String, Object>>) resp.get("docs");
            if (docs == null || docs.isEmpty()) return null;

            List<Map<String, Object>> results = new ArrayList<>();
            for (Map<String, Object> doc : docs) {
                Map<String, Object> item = new LinkedHashMap<>();
                item.put("title", doc.get("title"));

                List<String> authors = (List<String>) doc.get("author_name");
                item.put("author", (authors != null && !authors.isEmpty()) ? authors.get(0) : "");

                List<String> publishers = (List<String>) doc.get("publisher");
                item.put("publisher", (publishers != null && !publishers.isEmpty()) ? publishers.get(0) : "");

                List<String> isbns = (List<String>) doc.get("isbn");
                item.put("isbn", (isbns != null && !isbns.isEmpty()) ? isbns.get(0) : "");

                Integer year = (Integer) doc.get("first_publish_year");
                item.put("publishYear", year != null ? year.toString() : "");

                results.add(item);
            }

            Map<String, Object> result = new HashMap<>();
            result.put("source", "OpenLibrary");
            result.put("query", query);
            result.put("total", results.size());
            result.put("books", results);
            return objectMapper.writeValueAsString(result);

        } catch (Exception e) {
            System.err.println("[WebSearchUtil] OpenLibrary 搜索异常: " + e.getMessage());
            return null;
        }
    }

    // ============================================================
    // 通用网页获取
    // ============================================================

    /**
     * 获取任意 URL 的文本内容。由 LLM 按需调用，可用来查询豆瓣读书详情页等。
     */
    public String fetchUrl(String urlStr) {
        if (urlStr == null || urlStr.trim().isEmpty()) {
            return "{\"error\": \"URL 不能为空\"}";
        }
        try {
            String content = doGet(urlStr.trim());
            if (content == null) return "{\"error\": \"获取页面内容失败\"}";

            // 截取前 3000 字符，避免返回过大
            if (content.length() > 3000) {
                content = content.substring(0, 3000) + "...\n[内容已截断，仅显示前3000字符]";
            }
            Map<String, Object> result = new HashMap<>();
            result.put("url", urlStr);
            result.put("content", content);
            return objectMapper.writeValueAsString(result);

        } catch (Exception e) {
            return "{\"error\": \"获取页面内容异常: " + e.getMessage().replace("\"", "'") + "\"}";
        }
    }

    // ============================================================
    // HTTP GET 请求
    // ============================================================

    private String doGet(String urlStr) {
        HttpURLConnection conn = null;
        try {
            URL url = new URL(urlStr);
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setRequestProperty("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36");
            conn.setRequestProperty("Accept", "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8");
            conn.setRequestProperty("Accept-Language", "zh-CN,zh;q=0.9,en;q=0.8");
            conn.setConnectTimeout(8000);
            conn.setReadTimeout(8000);

            int status = conn.getResponseCode();
            if (status != 200) {
                System.err.println("[WebSearchUtil] HTTP " + status + " for " + urlStr);
                return null;
            }

            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) {
                    sb.append(line).append("\n");
                }
            }
            return sb.toString().trim();
        } catch (Exception e) {
            System.err.println("[WebSearchUtil] GET 请求异常: " + e.getMessage());
            return null;
        } finally {
            if (conn != null) conn.disconnect();
        }
    }
}
