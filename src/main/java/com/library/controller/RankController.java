/**
 * 作用：热门图书榜单控制器，为读者端和管理员端提供真实业务榜单。
 */
package com.library.controller;

import com.library.service.RankService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class RankController {
    @Autowired
    private RankService rankService;

    @RequestMapping("/rank")
    public ModelAndView readerRank(@RequestParam(value = "type", required = false) String type) {
        return rankPage(type, false);
    }

    @RequestMapping("/admin_rank.html")
    public ModelAndView adminRank(@RequestParam(value = "type", required = false) String type) {
        return rankPage(type, true);
    }

    private ModelAndView rankPage(String type, boolean adminView) {
        String normalizedType = rankService.normalizeType(type);
        ModelAndView mv = new ModelAndView("book_rank");
        mv.addObject("rankList", rankService.list(normalizedType, 20));
        mv.addObject("rankType", normalizedType);
        mv.addObject("adminView", adminView);
        return mv;
    }
}
