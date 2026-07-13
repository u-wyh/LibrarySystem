/**
 * 作用：图书评论与评分控制器，处理读者提交和管理员评论维护请求。
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.service.ReviewService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

@Controller
public class ReviewController {
    @Autowired
    private ReviewService reviewService;

    @RequestMapping(value = "/review", method = RequestMethod.POST)
    public String submit(@RequestParam("bookId") long bookId,
                         @RequestParam("rating") Integer rating,
                         @RequestParam("content") String content,
                         HttpSession session,
                         RedirectAttributes ra) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            ra.addFlashAttribute("error", "请先登录");
            return "redirect:/login.html";
        }
        try {
            reviewService.submit(readerCard.getReaderId(), bookId, rating, content);
            ra.addFlashAttribute("succ", "评论与评分提交成功");
        } catch (IllegalArgumentException e) {
            ra.addFlashAttribute("error", e.getMessage());
        } catch (RuntimeException e) {
            ra.addFlashAttribute("error", "评论提交失败，请稍后重试");
        }
        return "redirect:/reader_book_detail.html?bookId=" + bookId;
    }

    @RequestMapping("/admin_reviews.html")
    public ModelAndView adminReviews() {
        ModelAndView mv = new ModelAndView("admin_reviews");
        mv.addObject("reviews", reviewService.listAll());
        return mv;
    }

    @RequestMapping(value = "/review/delete", method = RequestMethod.POST)
    public String delete(@RequestParam("reviewId") long reviewId, RedirectAttributes ra) {
        if (reviewService.delete(reviewId)) {
            ra.addFlashAttribute("succ", "评论已删除");
        } else {
            ra.addFlashAttribute("error", "评论删除失败");
        }
        return "redirect:/admin_reviews.html";
    }
}
