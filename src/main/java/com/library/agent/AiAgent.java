/**
 * 作用：ReAct Agent 核心。实现 Thought → Action → Observation 循环，
 *      让 LLM 先推理再行动，通过多轮工具调用最终返回自然语言回复。
 *
 * 工作流程：
 *   User Message → Agent
 *     ↓
 *   [Thought: 分析意图] + [Action: searchBooks] → [Observation: 结果]
 *     ↓
 *   [Thought: 分析结果] + [Action: borrowBook] → [Observation: 结果]
 *     ↓
 *   [Thought: 确认完成] + [Final Answer: 自然回复]
 *     ↓
 *   返回给用户
 */
package com.library.agent;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.library.service.ChatMemoryService;
import com.library.util.AiClientUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.*;

@Component
public class AiAgent {

    @Autowired
    private AiClientUtil aiClient;

    @Autowired
    private AgentToolRegistry toolRegistry;

    @Autowired
    private ChatMemoryService chatMemoryService;

    private final ObjectMapper objectMapper = new ObjectMapper();

    /** 最大思考-行动轮数 */
    private static final int MAX_ROUNDS = 5;

    /** 从历史加载多少条消息（3 轮 = 6 条） */
    private static final int HISTORY_SIZE = 6;

    /**
     * 主入口：运行 ReAct 循环。
     *
     * @param userMessage 用户输入
     * @param readerId    读者 ID
     * @param readerName  读者名称
     * @param systemPrompt 系统提示词（含 ReAct 格式说明）
     * @return Agent 执行结果
     */
    public AgentResult run(String userMessage, long readerId, String readerName, String systemPrompt) {
        AgentResult result = new AgentResult();

        // 1. 构建消息列表：历史 + 当前用户消息
        List<Map<String, Object>> messages = new ArrayList<>();
        List<Map<String, Object>> history = chatMemoryService.getHistory(readerId, HISTORY_SIZE);
        messages.addAll(history);
        messages.add(msg("user", userMessage));

        // 2. 保存用户消息到记忆
        chatMemoryService.addMessage(readerId, "user", userMessage);

        // 3. 获取工具定义
        List<Map<String, Object>> tools = toolRegistry.getToolDefinitions();
        if (tools.isEmpty()) {
            System.err.println("[AiAgent] 警告：工具列表为空，检查 AgentTool 组件扫描");
        } else {
            System.out.println("[AiAgent] 已加载 " + tools.size() + " 个工具");
        }

        // 4. ReAct 循环
        for (int round = 0; round < MAX_ROUNDS; round++) {
            // 4a. Thought: 调用 LLM
            AiClientUtil.LmResponse lmResp = null;
            try {
                lmResp = aiClient.chatWithTools(systemPrompt, messages, tools);
            } catch (Exception e) {
                System.err.println("[AiAgent] LLM 调用异常: " + e.getClass().getName() + ": " + e.getMessage());
                e.printStackTrace(System.err);
            }
            if (lmResp == null) {
                System.err.println("[AiAgent] LLM 返回 null，请检查 API Key 和网络连接");
                result.setSuccess(false);
                result.setReply("抱歉，AI 服务暂时不可用，请稍后再试 😅");
                return result;
            }

            // 记录 Thought 步骤
            String thoughtContent = lmResp.content != null ? lmResp.content : "";
            AgentResult.ThoughtStep step = new AgentResult.ThoughtStep(round, thoughtContent);

            // 4b. 记录 assistant 消息（包含 Thought 文本）
            Map<String, Object> assistantMsg = new LinkedHashMap<>();
            assistantMsg.put("role", "assistant");
            assistantMsg.put("content", thoughtContent);
            if (lmResp.hasToolCalls()) {
                assistantMsg.put("tool_calls", toToolCallMessages(lmResp.toolCalls));
            }
            messages.add(assistantMsg);

            // 4c. 判断 LLM 是否给出了最终答案（无 tool_calls）
            if (!lmResp.hasToolCalls()) {
                // 保存最终回复到记忆
                chatMemoryService.addMessage(readerId, "assistant", thoughtContent);

                // 提取可能是图书的信息
                List<Map<String, Object>> books = extractBooksFromToolResults(messages);
                updateLastBook(readerId, books);

                // 标记为最终回答
                step.markFinal();
                result.addThought(step);

                result.setReply(thoughtContent);
                result.setBooks(books);
                result.setIntent("agent");
                return result;
            }

            // 4d. Action: 执行每个工具调用
            // 记录 action 信息
            List<String> actionNames = new ArrayList<>();
            List<String> actionArgsList = new ArrayList<>();
            List<String> observations = new ArrayList<>();

            for (AiClientUtil.ToolCall tc : lmResp.toolCalls) {
                String observation;
                try {
                    observation = toolRegistry.executeTool(tc.name, tc.arguments, readerId);
                } catch (Exception e) {
                    observation = "{\"error\": \"" + e.getMessage().replace("\"", "'") + "\"}";
                }

                actionNames.add(tc.name);
                actionArgsList.add(tc.arguments);
                observations.add(truncateObservation(observation, 200));

                // 4e. Observation: 工具结果送回 LLM
                Map<String, Object> toolMsg = new LinkedHashMap<>();
                toolMsg.put("role", "tool");
                toolMsg.put("tool_call_id", tc.id);
                toolMsg.put("content", observation);
                messages.add(toolMsg);
            }

            // 记录本轮的 Action 和 Observation
            step.withAction(
                String.join(", ", actionNames),
                actionArgsList.size() == 1 ? actionArgsList.get(0) : actionArgsList.toString()
            );
            step.withObservation(String.join("; ", observations));
            result.addThought(step);
        }

        // 超轮数限制，返回最后一条回复
        result.setReply("我已经尽力查找了，没有得到完整的答案，请再详细描述一下你的需求？😊");
        result.setBooks(extractBooksFromToolResults(messages));
        result.setIntent("agent");
        return result;
    }

    // ============================================================
    // 辅助方法
    // ============================================================

    /** 从 tool messages 中提取图书列表 */
    private List<Map<String, Object>> extractBooksFromToolResults(List<Map<String, Object>> messages) {
        Set<String> seen = new HashSet<>();
        List<Map<String, Object>> allBooks = new ArrayList<>();
        for (Map<String, Object> m : messages) {
            if ("tool".equals(m.get("role"))) {
                try {
                    String content = String.valueOf(m.get("content"));
                    @SuppressWarnings("unchecked")
                    Map<String, Object> data = objectMapper.readValue(content, Map.class);
                    Object booksObj = data.get("books");
                    if (booksObj instanceof List) {
                        @SuppressWarnings("unchecked")
                        List<Map<String, Object>> books = (List<Map<String, Object>>) booksObj;
                        for (Map<String, Object> book : books) {
                            Object name = book.get("name");
                            if (name != null && seen.add(name.toString())) {
                                allBooks.add(book);
                            }
                        }
                    }
                } catch (Exception ignored) {
                }
            }
        }
        return allBooks;
    }

    /** 更新记忆中的最近图书引用 */
    private void updateLastBook(long readerId, List<Map<String, Object>> books) {
        if (!books.isEmpty()) {
            Map<String, Object> first = books.get(0);
            Object bookIdObj = first.get("bookId");
            Object nameObj = first.get("name");
            if (nameObj != null) {
                chatMemoryService.setLastBook(readerId,
                        nameObj.toString(),
                        bookIdObj != null ? Long.valueOf(bookIdObj.toString()) : null);
            }
        }
    }

    private List<Map<String, Object>> toToolCallMessages(List<AiClientUtil.ToolCall> toolCalls) {
        List<Map<String, Object>> result = new ArrayList<>();
        for (AiClientUtil.ToolCall tc : toolCalls) {
            Map<String, Object> function = new LinkedHashMap<>();
            function.put("name", tc.name);
            function.put("arguments", tc.arguments != null ? tc.arguments : "{}");

            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", tc.id);
            item.put("type", "function");
            item.put("function", function);
            result.add(item);
        }
        return result;
    }

    private Map<String, Object> msg(String role, String content) {
        Map<String, Object> m = new HashMap<>();
        m.put("role", role);
        m.put("content", content);
        return m;
    }

    /** 截取工具返回结果用于展示 */
    private String truncateObservation(String json, int maxLen) {
        if (json == null) return "";
        // 尝试提取 success/error/message 缩略信息
        try {
            Map<String, Object> map = objectMapper.readValue(json, Map.class);
            Object msg = map.get("message");
            Object error = map.get("error");
            Object books = map.get("books");
            Object total = map.get("total");
            if (msg != null) return msg.toString();
            if (error != null) return "❌ " + error.toString();
            if (total != null && books instanceof List) {
                return "找到 " + total + " 本相关图书";
            }
        } catch (Exception ignored) {}
        // 截取原始 JSON
        return json.length() > maxLen ? json.substring(0, maxLen) + "..." : json;
    }
}
