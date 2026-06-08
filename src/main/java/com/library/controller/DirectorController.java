/**
 * 作用：馆长端大盘控制器。
 */
package com.library.controller;

import com.library.service.DirectorService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class DirectorController {

    @Autowired
    private DirectorService directorService;

    @RequestMapping({"/director_dashboard.html", "/admin_asset_dashboard.html"})
    public ModelAndView dashboard() {
        ModelAndView mv = new ModelAndView("director_dashboard");
        mv.addObject("summary", directorService.summary());
        mv.addObject("purchaseJson", directorService.purchaseRatioJson());
        mv.addObject("trendJson", directorService.monthlyTrendJson());
        mv.addObject("hotCategoryJson", directorService.hotCategoryJson());
        mv.addObject("readerActiveJson", directorService.readerActiveJson());
        return mv;
    }
}
