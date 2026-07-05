/**
 * 作用：系统管理员 - 系统日志查询 Controller
 * 路由：/admin_system_log.html(列表 + 搜索)
 */
package com.library.controller;

import com.library.service.SystemLogService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import java.util.Map;

@Controller
public class AdminSystemLogController {

    @Autowired
    private SystemLogService systemLogService;

    @RequestMapping(value = "/admin_system_log.html", method = RequestMethod.GET)
    public ModelAndView systemLog(@RequestParam(value = "logType", required = false) String logType,
                                  @RequestParam(value = "keyword", required = false) String keyword,
                                  @RequestParam(value = "startDate", required = false) String startDate,
                                  @RequestParam(value = "endDate", required = false) String endDate,
                                  @RequestParam(value = "page", required = false, defaultValue = "1") int page) {
        int pageSize = 20;
        Map<String, Object> result = systemLogService.searchLogs(logType, keyword, startDate, endDate, page, pageSize);

        ModelAndView mv = new ModelAndView("admin_system_log");
        mv.addObject("logs", result.get("logs"));
        mv.addObject("total", result.get("total"));
        mv.addObject("currentPage", result.get("currentPage"));
        mv.addObject("totalPages", result.get("totalPages"));
        mv.addObject("pageSize", pageSize);
        // 回填搜索条件
        mv.addObject("logType", logType == null ? "" : logType);
        mv.addObject("keyword", keyword == null ? "" : keyword);
        mv.addObject("startDate", startDate == null ? "" : startDate);
        mv.addObject("endDate", endDate == null ? "" : endDate);
        return mv;
    }
}
