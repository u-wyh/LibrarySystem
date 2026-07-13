/**
 * 作用：AI HTTP 客户端工具，封装 LLM API 调用。
 * 支持 OpenAI 兼容接口（SiliconFlow / DeepSeek / OpenAI）。
 * 调用失败时返回 null，上层自行降级。
 */
package com.library.util;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;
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

    /**
     * 检查 API Key 是否已配置。
     */
    public boolean isConfigured() {
        return apiKey != null && !apiKey.trim().isEmpty();
    }

    /**
     * 调用 LLM 聊天接口，返回模型回复文本。
     *
     * @param systemPrompt 系统提示词
     * @param userMessage  用户消息
     * @return 模型回复文本，失败返回 null
     */
    public String chat(String systemPrompt, String userMessage) {
        if (!isConfigured()) {
            return null;
        }

        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("model", model);

            List<Map<String, String>> messages = new ArrayList<>();
            if (systemPrompt != null && !systemPrompt.isEmpty()) {
                Map<String, String> sys = new HashMap<>();
                sys.put("role", "system");
                sys.put("content", systemPrompt);
                messages.add(sys);
            }
            Map<String, String> user = new HashMap<>();
            user.put("role", "user");
            user.put("content", userMessage);
            messages.add(user);

            requestBody.put("messages", messages);
            requestBody.put("temperature", 0.3);
            requestBody.put("max_tokens", 512);

            String jsonBody = objectMapper.writeValueAsString(requestBody);

            String response = doPost(endpoint, jsonBody);

            if (response == null) {
                return null;
            }

            @SuppressWarnings("unchecked")
            Map<String, Object> respMap = objectMapper.readValue(response, Map.class);
            List<Map<String, Object>> choices = (List<Map<String, Object>>) respMap.get("choices");
            if (choices != null && !choices.isEmpty()) {
                Map<String, Object> choice = choices.get(0);
                Map<String, Object> message = (Map<String, Object>) choice.get("message");
                if (message != null) {
                    return (String) message.get("content");
                }
            }

            return null;
        } catch (Exception e) {
            System.err.println("[AiClientUtil] LLM 调用异常: " + e.getMessage());
            return null;
        }
    }

    /**
     * 执行 HTTP POST 请求。
     */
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
                // 读取错误流
                StringBuilder errorMsg = new StringBuilder();
                try (BufferedReader br = new BufferedReader(
                        new InputStreamReader(conn.getErrorStream(), StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = br.readLine()) != null) {
                        errorMsg.append(line);
                    }
                }
                System.err.println("[AiClientUtil] HTTP " + status + ": " + errorMsg);
                return null;
            }

            StringBuilder response = new StringBuilder();
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) {
                    response.append(line);
                }
            }
            return response.toString();
        } catch (Exception e) {
            System.err.println("[AiClientUtil] 请求异常: " + e.getMessage());
            return null;
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }
}
