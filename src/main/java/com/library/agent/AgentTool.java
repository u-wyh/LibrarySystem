/**
 * 作用：Agent 工具接口。所有 ReAct Agent 可调用的工具都实现此接口。
 *      每个工具是一个独立类，保持单一职责。
 */
package com.library.agent;

import java.util.Map;

public interface AgentTool {

    /** 工具名称（用于 LLM function calling 的 name 字段） */
    String getName();

    /** 工具描述（告诉 LLM 何时调用此工具） */
    String getDescription();

    /** 工具参数 JSON Schema */
    Map<String, Object> getParameters();

    /** 执行工具，返回 JSON 字符串（将作为 tool message 的 content 返回给 LLM） */
    String execute(String argsJson, long readerId) throws Exception;
}
