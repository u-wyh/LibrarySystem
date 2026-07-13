/**
 * 作用：读者行为分析控制器，为管理员展示行为汇总、活跃读者和最近行为。
 */
package com.library.controller;

import com.library.service.BehaviorService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class BehaviorController {
    @Autowired
    private BehaviorService behaviorService;

    @RequestMapping("/behavior")
    public ModelAndView behavior(@RequestParam(value = "readerId", required = false) Long readerId) {
        ModelAndView mv = new ModelAndView("admin_behavior");
        mv.addObject("readerId", readerId);
        mv.addObject("summary", behaviorService.summarizeByType(readerId));
        mv.addObject("topReaders", behaviorService.listTopReaders(10));
        mv.addObject("behaviors", behaviorService.listRecent(readerId, 50));
        return mv;
    }
}
