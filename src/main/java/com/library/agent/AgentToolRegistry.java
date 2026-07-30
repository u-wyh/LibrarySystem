/**
 * 作用：Agent 工具注册表，集中管理所有可用工具。
 *       通过 Spring 注入自动收集所有 AgentTool 实现。
 */
package com.library.agent;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;
import java.util.*;

@Component
public class AgentToolRegistry {

    @Autowired(required = false)
    private List<AgentTool> allTools;

    private Map<String, AgentTool> toolMap;

    @PostConstruct
    public void init() {
        toolMap = new LinkedHashMap<>();
        if (allTools != null) {
            for (AgentTool tool : allTools) {
                toolMap.put(tool.getName(), tool);
            }
        }
    }

    /** 获取所有工具（用于 LLM tool definitions） */
    public List<Map<String, Object>> getToolDefinitions() {
        List<Map<String, Object>> tools = new ArrayList<>();
        for (AgentTool tool : toolMap.values()) {
            tools.add(toolSpec(tool));
        }
        return tools;
    }

    /** 按名称执行工具 */
    public String executeTool(String name, String argsJson, long readerId) throws Exception {
        AgentTool tool = toolMap.get(name);
        if (tool == null) return "{\"error\": \"未知工具: " + name + "\"}";
        return tool.execute(argsJson, readerId);
    }

    /** 获取某个工具实例（用于特殊场景需要直接引用） */
    @SuppressWarnings("unchecked")
    public <T extends AgentTool> T getTool(String name) {
        return (T) toolMap.get(name);
    }

    public int size() { return toolMap.size(); }

    public boolean hasTool(String name) { return toolMap.containsKey(name); }

    private Map<String, Object> toolSpec(AgentTool tool) {
        Map<String, Object> func = new LinkedHashMap<>();
        func.put("name", tool.getName());
        func.put("description", tool.getDescription());
        func.put("parameters", tool.getParameters());

        Map<String, Object> spec = new LinkedHashMap<>();
        spec.put("type", "function");
        spec.put("function", func);
        return spec;
    }
}
