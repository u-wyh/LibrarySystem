/**
 * 作用：存储过程触发控制器，供管理员手动触发过期预约清理等后台任务。
 */
package com.library.controller;

import com.library.service.ProcedureService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;
import java.util.Map;

@Controller
public class ProcedureController {

    @Autowired
    private ProcedureService procedureService;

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
}
