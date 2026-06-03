/**
 * 作用：存储过程触发控制器，供管理员手动触发批量逾期审查、
 *      过期预约清理等后台任务，并展示处理结果。
 */
package com.library.controller;

import com.library.service.ProcedureService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Map;

@Controller
public class ProcedureController {

    @Autowired
    private ProcedureService procedureService;

    @RequestMapping("/admin_run_overdue_check.html")
    public String runOverdueCheck(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            RedirectAttributes redirectAttributes) {
        Date start = parseDate(startDate);
        Date end = parseDate(endDate);
        List<Map<String, Object>> results = procedureService.runOverdueFinesCheck(start, end);
        if (results.isEmpty()) {
            redirectAttributes.addFlashAttribute("succ", "逾期审查完成：当前无新的逾期记录需要处理。");
        } else {
            redirectAttributes.addFlashAttribute("succ",
                    "逾期审查完成，共处理 " + results.size() + " 条逾期记录。");
            redirectAttributes.addFlashAttribute("overdueResults", results);
        }
        return "redirect:/admin_main.html";
    }

    @RequestMapping("/admin_run_expired_cleanup.html")
    public String runExpiredCleanup(RedirectAttributes redirectAttributes) {
        List<Map<String, Object>> results = procedureService.runExpiredReservationCleanup();
        if (results.isEmpty()) {
            redirectAttributes.addFlashAttribute("succ", "过期预约清理完成：当前无过期预约需要处理。");
        } else {
            redirectAttributes.addFlashAttribute("succ",
                    "过期预约清理完成，共处理 " + results.size() + " 条过期预约。");
        }
        return "redirect:/admin_main.html";
    }

    /**
     * 将日期字符串解析为 java.util.Date。
     */
    private Date parseDate(String dateStr) {
        if (dateStr == null || dateStr.trim().isEmpty()) {
            return null;
        }
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            return sdf.parse(dateStr.trim());
        } catch (Exception e) {
            return null;
        }
    }
}
