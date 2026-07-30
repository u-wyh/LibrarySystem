/**
 * 作用：Agent 执行结果，包含最终的自然语言回复、过程中提取的图书列表，
 *      以及完整的思维链（Thought → Action → Observation 步骤）。
 */
package com.library.agent;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class AgentResult {

    private boolean success;
    private String reply;
    private List<Map<String, Object>> books;
    private String intent;
    private List<ThoughtStep> thoughts = new ArrayList<>();

    public AgentResult() {
        this.success = true;
        this.books = new ArrayList<>();
    }

    public AgentResult(boolean success, String reply) {
        this.success = success;
        this.reply = reply;
        this.books = new ArrayList<>();
    }

    public boolean isSuccess() { return success; }
    public void setSuccess(boolean success) { this.success = success; }

    public String getReply() { return reply; }
    public void setReply(String reply) { this.reply = reply; }

    public List<Map<String, Object>> getBooks() { return books; }
    public void setBooks(List<Map<String, Object>> books) { this.books = books; }

    public String getIntent() { return intent; }
    public void setIntent(String intent) { this.intent = intent; }

    public List<ThoughtStep> getThoughts() { return thoughts; }
    public void setThoughts(List<ThoughtStep> thoughts) { this.thoughts = thoughts; }

    /** 添加一个思维步骤 */
    public void addThought(ThoughtStep step) {
        thoughts.add(step);
    }

    /** 转为 Controller 返回给前端的 Map */
    public Map<String, Object> toMap() {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("success", success);
        map.put("reply", reply != null ? reply : "");
        map.put("books", books != null ? books : new ArrayList<>());
        if (intent != null) map.put("intent", intent);
        if (!thoughts.isEmpty()) {
            List<Map<String, Object>> thoughtMaps = new ArrayList<>();
            for (ThoughtStep ts : thoughts) {
                Map<String, Object> tm = new LinkedHashMap<>();
                tm.put("round", ts.round);
                tm.put("thought", ts.thought);
                tm.put("action", ts.action);
                tm.put("actionArgs", ts.actionArgs);
                tm.put("observation", ts.observation);
                tm.put("isFinal", ts.isFinal);
                thoughtMaps.add(tm);
            }
            map.put("thoughts", thoughtMaps);
        }
        return map;
    }

    /**
     * 思维链中的一个步骤。包含 LLM 的推理文本、调用的工具、工具的返回结果。
     */
    public static class ThoughtStep {
        int round;            // 第几轮
        String thought;       // LLM 的推理文本（Thought）
        String action;        // 调用的工具名称（Action），如 "searchBooks"，没有则为 null
        String actionArgs;    // 工具参数摘要，没有则为 null
        String observation;   // 工具返回结果摘要，没有则为 null
        boolean isFinal;      // 是否是最终回答步骤

        public ThoughtStep() {}

        public ThoughtStep(int round, String thought) {
            this.round = round;
            this.thought = thought;
        }

        public ThoughtStep withAction(String action, String actionArgs) {
            this.action = action;
            this.actionArgs = actionArgs;
            return this;
        }

        public ThoughtStep withObservation(String observation) {
            this.observation = observation;
            return this;
        }

        public ThoughtStep markFinal() {
            this.isFinal = true;
            return this;
        }

        public int getRound() { return round; }
        public String getThought() { return thought; }
        public String getAction() { return action; }
        public String getActionArgs() { return actionArgs; }
        public String getObservation() { return observation; }
        public boolean isFinal() { return isFinal; }
    }
}
