package com.library.controller;

import com.library.service.RedisCacheService;
import com.library.service.StatisticsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Map;

@Controller
public class StatisticsController {
    @Autowired
    private StatisticsService statisticsService;
    @Autowired
    private RedisCacheService redisCacheService;

    @RequestMapping("/admin_statistics.html")
    public ModelAndView dashboard() {
        ModelAndView mv = new ModelAndView("admin_statistics");
        mv.addObject("dashboard", statisticsService.dashboard());
        mv.addObject("cacheStatus", redisCacheService.status());
        return mv;
    }

    @RequestMapping("/admin_cache_toggle.html")
    public String toggleCache(@RequestParam("enabled") boolean enabled, RedirectAttributes ra) {
        redisCacheService.setEnabled(enabled);
        ra.addFlashAttribute("succ", enabled ? "Redis 高并发缓存已开启" : "Redis 高并发缓存已关闭");
        return "redirect:/admin_statistics.html";
    }

    @RequestMapping("/admin_cache_benchmark.html")
    public String benchmark(@RequestParam(value = "users", defaultValue = "20") int users,
                            @RequestParam(value = "requestsPerUser", defaultValue = "10") int requestsPerUser,
                            @RequestParam(value = "suite", defaultValue = "false") boolean suite,
                            RedirectAttributes ra) {
        if (suite) {
            Map<String, Object> result = statisticsService.runCacheBenchmarkSuite(requestsPerUser);
            ra.addFlashAttribute("benchmarkSuite", result);
            ra.addFlashAttribute("succ", "多组并发对比实验已完成");
        } else {
            Map<String, Object> result = statisticsService.runCacheBenchmark(users, requestsPerUser);
            ra.addFlashAttribute("benchmark", result);
            ra.addFlashAttribute("succ", "并发对比实验已完成");
        }
        return "redirect:/admin_statistics.html";
    }

    @RequestMapping("/api/statistics/overview")
    @ResponseBody
    public Map<String, Object> overview() {
        return statisticsService.dashboard();
    }

    @RequestMapping("/api/cache/status")
    @ResponseBody
    public Map<String, Object> cacheStatus() {
        return redisCacheService.status();
    }
}
