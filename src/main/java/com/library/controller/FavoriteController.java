/**
 * 作用：图书收藏控制器，处理收藏切换和“我的收藏”页面请求。
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.service.BookService;
import com.library.service.FavoriteService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

@Controller
public class FavoriteController {
    @Autowired
    private FavoriteService favoriteService;

    @Autowired
    private BookService bookService;

    @RequestMapping("/favorites.html")
    public ModelAndView myFavorites(HttpSession session) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            return new ModelAndView("redirect:/login.html");
        }
        ModelAndView mv = new ModelAndView("reader_favorites");
        mv.addObject("favorites", favoriteService.listByReader(readerCard.getReaderId()));
        return mv;
    }

    @RequestMapping(value = "/favorite", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> favorite(@RequestParam("bookId") long bookId,
                                        @RequestParam(value = "action", required = false) String action,
                                        HttpSession session) {
        Map<String, Object> result = new HashMap<>();
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            result.put("ok", false);
            result.put("loggedIn", false);
            result.put("msg", "请先登录");
            return result;
        }
        if (bookService.getBook(bookId) == null) {
            result.put("ok", false);
            result.put("msg", "图书不存在");
            return result;
        }
        try {
            boolean target;
            if ("add".equals(action)) {
                target = true;
            } else if ("remove".equals(action)) {
                target = false;
            } else {
                target = !favoriteService.isFavorite(readerCard.getReaderId(), bookId);
            }
            favoriteService.setFavorite(readerCard.getReaderId(), bookId, target);
            boolean current = favoriteService.isFavorite(readerCard.getReaderId(), bookId);
            result.put("ok", current == target);
            result.put("favorite", current);
            result.put("msg", current ? "收藏成功" : "已取消收藏");
        } catch (RuntimeException e) {
            result.put("ok", false);
            result.put("msg", "收藏操作失败，请稍后重试");
        }
        return result;
    }
}
