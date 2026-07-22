/**
 * 作用：AI HTTP 客户端工具，封装 LLM API 调用，支持 Streaming 和 Tool Calling。
 * 兼容 OpenAI 格式（SiliconFlow / DeepSeek / OpenAI）。
 */
package com.library.util;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.*;

@Component
public class AiClientUtil {

    @Value("${ai.llm.endpoint}")
    private String endpoint;

    @Value("${ai.llm.apiKey:}")
    private String apiKey;

    @Value("${ai.llm.model}")
    private String model;

    @Value("${ai.llm.timeout:30}")
    private int timeout;

    private final ObjectMapper objectMapper = new ObjectMapper();

    public boolean isConfigured() {
        return apiKey != null && !apiKey.trim().isEmpty();
    }

    // ============================================================
    // 简单对话
    // ============================================================

    public String chat(String systemPrompt, String userMessage) {
        if (!isConfigured()) return null;

        List<Map<String, Object>> messages = new ArrayList<>();
        if (systemPrompt != null && !systemPrompt.isEmpty()) {
            messages.add(msg("system", systemPrompt));
        }
        messages.add(msg("user", userMessage));

        Map<String, Object> response = callLLM(messages, null);
        return response != null ? (String) response.get("content") : null;
    }

    // ============================================================
    // 支持 Tool Calling 的对话
    // ============================================================

    /**
     * 调用 LLM，如果响应中包含 tool_calls 则返回它们，
     * 否则返回纯文本回复。
     */
    public LmResponse chatWithTools(String systemPrompt, List<Map<String, Object>> messages,
                                     List<Map<String, Object>> tools) {
        if (!isConfigured()) {
            return null;
        }

        // 确保第一条是 system prompt
        List<Map<String, Object>> fullMessages = new ArrayList<>();
        if (systemPrompt != null && !systemPrompt.isEmpty()) {
            fullMessages.add(msg("system", systemPrompt));
        }
        if (messages != null) {
            fullMessages.addAll(messages);
        }

        Map<String, Object> response = callLLM(fullMessages, tools);
        return parseResponse(response);
    }

    /**
     * 多轮 Tool Calling：调用 LLM → 执行工具 → 再调 LLM → 直到返回文本。
     * maxRounds 防止无限循环。
     */
    public LmResponse chatWithToolLoop(String systemPrompt, String userMessage,
                                        List<Map<String, Object>> tools,
                                        ToolExecutor executor, int maxRounds) {
        if (!isConfigured()) return null;

        List<Map<String, Object>> messages = new ArrayList<>();
        if (systemPrompt != null && !systemPrompt.isEmpty()) {
            messages.add(msg("system", systemPrompt));
        }
        messages.add(msg("user", userMessage));

        for (int round = 0; round < maxRounds; round++) {
            Map<String, Object> response = callLLM(messages, tools);
            LmResponse lmResp = parseResponse(response);
            if (lmResp == null) return null;

            // LLM 返回纯文本 → 完成
            if (lmResp.content != null && (lmResp.toolCalls == null || lmResp.toolCalls.isEmpty())) {
                return lmResp;
            }

            // 执行工具调用
            if (lmResp.toolCalls != null) {
                for (ToolCall tc : lmResp.toolCalls) {
                    String result = executor.execute(tc.name, tc.arguments);
                    // 把工具结果加入对话
                    Map<String, Object> toolMsg = new HashMap<>();
                    toolMsg.put("role", "tool");
                    toolMsg.put("tool_call_id", tc.id);
                    toolMsg.put("content", result);
                    messages.add(toolMsg);
                }
            }
        }

        // 超出最大轮次，返回最后一条 assistant 消息
        return null;
    }

    // ============================================================
    // 内部方法
    // ============================================================

    @SuppressWarnings("unchecked")
    private Map<String, Object> callLLM(List<Map<String, Object>> messages,
                                          List<Map<String, Object>> tools) {
        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("model", model);
            requestBody.put("messages", messages);
            requestBody.put("temperature", 0.3);
            requestBody.put("max_tokens", 2048);
            if (tools != null && !tools.isEmpty()) {
                requestBody.put("tools", tools);
                requestBody.put("tool_choice", "auto");
            }

            String jsonBody = objectMapper.writeValueAsString(requestBody);
            String response = doPost(endpoint, jsonBody);
            if (response == null) return null;

            Map<String, Object> respMap = objectMapper.readValue(response, Map.class);
            List<Map<String, Object>> choices = (List<Map<String, Object>>) respMap.get("choices");
            if (choices == null || choices.isEmpty()) return null;

            return (Map<String, Object>) choices.get(0);
        } catch (Exception e) {
            System.err.println("[AiClientUtil] LLM 调用异常: " + e.getMessage());
            return null;
        }
    }

    @SuppressWarnings("unchecked")
    private LmResponse parseResponse(Map<String, Object> choice) {
        if (choice == null) return null;
        Map<String, Object> message = (Map<String, Object>) choice.get("message");
        if (message == null) return null;

        LmResponse resp = new LmResponse();
        resp.content = (String) message.get("content");

        List<Map<String, Object>> rawToolCalls = (List<Map<String, Object>>) message.get("tool_calls");
        if (rawToolCalls != null) {
            resp.toolCalls = new ArrayList<>();
            for (Map<String, Object> tc : rawToolCalls) {
                ToolCall t = new ToolCall();
                t.id = (String) tc.get("id");
                Map<String, Object> func = (Map<String, Object>) tc.get("function");
                if (func != null) {
                    t.name = (String) func.get("name");
                    t.arguments = (String) func.get("arguments");
                }
                resp.toolCalls.add(t);
            }
        }

        return resp;
    }

    private String doPost(String urlStr, String jsonBody) {
        HttpURLConnection conn = null;
        try {
            URL url = new URL(urlStr);
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setRequestProperty("Authorization", "Bearer " + apiKey);
            conn.setConnectTimeout(timeout * 1000);
            conn.setReadTimeout(timeout * 1000);
            conn.setDoOutput(true);

            try (OutputStream os = conn.getOutputStream()) {
                byte[] input = jsonBody.getBytes(StandardCharsets.UTF_8);
                os.write(input, 0, input.length);
            }

            int status = conn.getResponseCode();
            if (status != 200) {
                StringBuilder err = new StringBuilder();
                try (BufferedReader br = new BufferedReader(
                        new InputStreamReader(conn.getErrorStream(), StandardCharsets.UTF_8))) {
                    String line; while ((line = br.readLine()) != null) err.append(line);
                }
                System.err.println("[AiClientUtil] HTTP " + status + ": " + err);
                return null;
            }

            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line; while ((line = br.readLine()) != null) sb.append(line);
            }
            return sb.toString();
        } catch (Exception e) {
            System.err.println("[AiClientUtil] 请求异常: " + e.getMessage());
            return null;
        } finally {
            if (conn != null) conn.disconnect();
        }
    }

    private Map<String, Object> msg(String role, String content) {
        Map<String, Object> m = new HashMap<>();
        m.put("role", role);
        m.put("content", content);
        return m;
    }

    // ============================================================
    // 响应模型
    // ============================================================

    public static class LmResponse {
        public String content;
        public List<ToolCall> toolCalls;

        public boolean hasToolCalls() {
            return toolCalls != null && !toolCalls.isEmpty();
        }
    }

    public static class ToolCall {
        public String id;
        public String name;
        public String arguments; // JSON string
    }

    /**
     * 工具执行器接口。
     */
    public interface ToolExecutor {
        /**
         * 执行工具，返回结果字符串（将作为 tool message 发给 LLM）。
         */
        String execute(String toolName, String argumentsJson);
    }
}
