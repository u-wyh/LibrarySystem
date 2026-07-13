/**
 * 作用：Embedding 工具，调用外部 Embedding API 生成向量，并提供余弦相似度计算。
 * 接口兼容 OpenAI Embedding 格式（SiliconFlow / DeepSeek / OpenAI）。
 */
package com.library.util;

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
public class EmbeddingUtil {

    @Value("${ai.embedding.endpoint}")
    private String endpoint;

    @Value("${ai.embedding.apiKey:}")
    private String apiKey;

    @Value("${ai.embedding.model}")
    private String model;

    @Value("${ai.embedding.timeout:15}")
    private int timeout;

    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 检查 Embedding API Key 是否已配置。
     */
    public boolean isConfigured() {
        return apiKey != null && !apiKey.trim().isEmpty();
    }

    /**
     * 将文本转为 Embedding 向量。
     *
     * @param text 输入文本
     * @return float 数组（向量），失败返回 null
     */
    public float[] getEmbedding(String text) {
        if (!isConfigured()) {
            return null;
        }

        try {
            Map<String, Object> requestBody = new HashMap<>();
            requestBody.put("model", model);
            requestBody.put("input", text);

            String jsonBody = objectMapper.writeValueAsString(requestBody);
            String response = doPost(endpoint, jsonBody);

            if (response == null) {
                return null;
            }

            @SuppressWarnings("unchecked")
            Map<String, Object> respMap = objectMapper.readValue(response, Map.class);
            List<Map<String, Object>> data = (List<Map<String, Object>>) respMap.get("data");
            if (data != null && !data.isEmpty()) {
                List<Double> embeddingList = (List<Double>) data.get(0).get("embedding");
                if (embeddingList != null) {
                    float[] result = new float[embeddingList.size()];
                    for (int i = 0; i < embeddingList.size(); i++) {
                        result[i] = embeddingList.get(i).floatValue();
                    }
                    return result;
                }
            }
            return null;
        } catch (Exception e) {
            System.err.println("[EmbeddingUtil] API 调用异常: " + e.getMessage());
            return null;
        }
    }

    /**
     * 计算两个向量的余弦相似度。
     *
     * @param a 向量 a
     * @param b 向量 b
     * @return 相似度 [-1, 1]，向量为 null 或长度不同返回 -1
     */
    public double cosineSimilarity(float[] a, float[] b) {
        if (a == null || b == null || a.length != b.length) {
            return -1;
        }

        double dotProduct = 0;
        double normA = 0;
        double normB = 0;

        for (int i = 0; i < a.length; i++) {
            dotProduct += a[i] * b[i];
            normA += a[i] * a[i];
            normB += b[i] * b[i];
        }

        double denominator = Math.sqrt(normA) * Math.sqrt(normB);
        if (denominator == 0) {
            return 0;
        }
        return dotProduct / denominator;
    }

    /**
     * 将 float[] 向量转为 JSON 字符串（供数据库 TEXT 字段存储）。
     */
    public String vectorToJson(float[] vector) {
        if (vector == null) {
            return "[]";
        }
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < vector.length; i++) {
            if (i > 0) sb.append(",");
            sb.append(vector[i]);
        }
        sb.append("]");
        return sb.toString();
    }

    /**
     * 将 JSON 字符串解析为 float[] 向量。
     */
    public float[] jsonToVector(String json) {
        if (json == null || json.trim().isEmpty() || json.equals("[]")) {
            return null;
        }
        try {
            com.fasterxml.jackson.databind.ObjectMapper mapper = new com.fasterxml.jackson.databind.ObjectMapper();
            List<Double> list = mapper.readValue(json,
                    new com.fasterxml.jackson.core.type.TypeReference<List<Double>>() {});
            float[] result = new float[list.size()];
            for (int i = 0; i < list.size(); i++) {
                result[i] = list.get(i).floatValue();
            }
            return result;
        } catch (Exception e) {
            System.err.println("[EmbeddingUtil] 解析向量 JSON 失败: " + e.getMessage());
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
                StringBuilder errorMsg = new StringBuilder();
                try (BufferedReader br = new BufferedReader(
                        new InputStreamReader(conn.getErrorStream(), StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = br.readLine()) != null) {
                        errorMsg.append(line);
                    }
                }
                System.err.println("[EmbeddingUtil] HTTP " + status + ": " + errorMsg);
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
            System.err.println("[EmbeddingUtil] 请求异常: " + e.getMessage());
            return null;
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }
}
