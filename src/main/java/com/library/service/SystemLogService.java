/**
 * 作用：系统日志服务层，提供日志写入与查询能力
 */
package com.library.service;

import com.library.bean.SystemLog;
import com.library.dao.SystemLogDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import javax.servlet.http.HttpServletRequest;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class SystemLogService {

    @Autowired
    private SystemLogDao logDao;

    /**
     * 快速记录一条操作日志
     *
     * @param logType    操作类型（LOGIN/BORROW/...）
     * @param userType   操作用户类型（ADMIN/LIBRARIAN/READER/SYSTEM）
     * @param userId     操作用户ID
     * @param username   操作用户名
     * @param action     操作描述
     * @param targetType 目标对象类型
     * @param targetId   目标对象ID
     * @param detail     详细信息
     * @param request    HTTP 请求（用于取 IP），可为空
     */
    public void recordLog(String logType, String userType, Long userId, String username,
                          String action, String targetType, Long targetId, String detail,
                          HttpServletRequest request) {
        try {
            SystemLog log = new SystemLog();
            log.setLogType(logType);
            log.setUserType(userType);
            log.setUserId(userId);
            log.setUsername(username);
            log.setAction(action);
            log.setTargetType(targetType);
            log.setTargetId(targetId);
            log.setDetail(detail);
            log.setIpAddress(resolveIp(request));
            log.setStatus("SUCCESS");
            logDao.insertLog(log);
        } catch (Exception e) {
            // 日志写入失败不应阻塞业务，记录到 stderr 即可
            System.err.println("[SystemLogService] 写日志失败: " + e.getMessage());
        }
    }

    /**
     * 记录失败日志
     */
    public void recordFail(String logType, String userType, Long userId, String username,
                           String action, String errorMsg, HttpServletRequest request) {
        try {
            SystemLog log = new SystemLog();
            log.setLogType(logType);
            log.setUserType(userType);
            log.setUserId(userId);
            log.setUsername(username);
            log.setAction(action);
            log.setErrorMsg(errorMsg);
            log.setIpAddress(resolveIp(request));
            log.setStatus("FAIL");
            logDao.insertLog(log);
        } catch (Exception e) {
            System.err.println("[SystemLogService] 写失败日志失败: " + e.getMessage());
        }
    }

    /**
     * 分页查询日志
     */
    public Map<String, Object> searchLogs(String logType, String keyword, String startDate,
                                          String endDate, int page, int pageSize) {
        if (page < 1) {
            page = 1;
        }
        if (pageSize < 1) {
            pageSize = 20;
        }
        Map<String, Object> params = new HashMap<>();
        params.put("logType", logType);
        params.put("keyword", keyword);
        params.put("startDate", startDate);
        params.put("endDate", endDate);
        params.put("offset", (page - 1) * pageSize);
        params.put("pageSize", pageSize);

        List<SystemLog> logs = logDao.searchLogs(params);
        int total = logDao.countLogs(params);

        Map<String, Object> result = new HashMap<>();
        result.put("logs", logs);
        result.put("total", total);
        result.put("currentPage", page);
        result.put("pageSize", pageSize);
        int totalPages = pageSize == 0 ? 1 : (total + pageSize - 1) / pageSize;
        result.put("totalPages", totalPages == 0 ? 1 : totalPages);
        return result;
    }

    private String resolveIp(HttpServletRequest request) {
        if (request == null) {
            return "0.0.0.0";
        }
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("X-Real-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        return ip;
    }
}
