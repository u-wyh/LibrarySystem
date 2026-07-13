/**
 * 作用：管理员借阅规则配置控制器。
 */
package com.library.controller;

import com.library.bean.BorrowRule;
import com.library.service.BorrowRuleService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
public class BorrowRuleController {

    @Autowired
    private BorrowRuleService borrowRuleService;

    @RequestMapping("/admin_borrow_rules.html")
    public ModelAndView list() {
        ModelAndView mv = new ModelAndView("admin_borrow_rules");
        mv.addObject("rules", borrowRuleService.listAll());
        return mv;
    }

    @RequestMapping("/admin_borrow_rule_update.html")
    public String update(BorrowRule rule, RedirectAttributes ra) {
        if (borrowRuleService.updateRule(rule)) {
            ra.addFlashAttribute("succ", "借阅规则已保存");
        } else {
            ra.addFlashAttribute("error", "保存失败，请确认规则类型是否存在");
        }
        return "redirect:/admin_borrow_rules.html";
    }
}
