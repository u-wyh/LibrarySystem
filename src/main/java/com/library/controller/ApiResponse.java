package com.library.controller;

import java.util.LinkedHashMap;
import java.util.Map;

/** 小程序 API 的统一响应工厂。 */
public final class ApiResponse {
    private ApiResponse() {}

    public static Map<String, Object> ok(Object data) {
        return of(0, "成功", data);
    }

    public static Map<String, Object> ok(String message, Object data) {
        return of(0, message, data);
    }

    public static Map<String, Object> fail(int code, String message) {
        return of(code, message, null);
    }

    private static Map<String, Object> of(int code, String message, Object data) {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("code", code);
        result.put("message", message);
        result.put("data", data);
        return result;
    }
}
