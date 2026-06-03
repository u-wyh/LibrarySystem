/**
 * 作用：图书预约控制器。
 * 读者端：/reservation/add, /reservation/list, /reservation/cancel
 * 馆员端预约管理由 LibrarianController 提供（/lib/* 前缀）
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.service.ReservationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.util.HashMap;
import java.util.Map;

@Controller
public class ReservationController {

    @Autowired
    private ReservationService reservationService;

    @RequestMapping("/reservation/add.html")
    @ResponseBody
    public Map<String, Object> addReservation(@RequestParam("bookId") long bookId, HttpSession session) {
        Map<String, Object> res = new HashMap<>();
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            res.put("ok", false);
            res.put("msg", "请先登录");
            return res;
        }
        return reservationService.reserve(readerCard.getReaderId(), bookId);
    }

    @RequestMapping("/reservation/list.html")
    public ModelAndView myReservations(HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_reservation");
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            return new ModelAndView("redirect:/login.html");
        }
        mv.addObject("reservations", reservationService.listByReader(readerCard.getReaderId()));
        return mv;
    }

    @RequestMapping("/reservation/cancel.html")
    public String cancelMine(@RequestParam("resvId") long resvId, HttpSession session, RedirectAttributes ra) {
        ReaderCard readerCard = (ReaderCard) session.getAttribute("readercard");
        if (readerCard == null) {
            return "redirect:/login.html";
        }
        if (reservationService.cancelByReader(resvId, readerCard.getReaderId())) {
            ra.addFlashAttribute("succ", "已取消预约");
        } else {
            ra.addFlashAttribute("error", "取消失败");
        }
        return "redirect:/reservation/list.html";
    }

    // 馆员端的预约管理页面与动作已迁移到 LibrarianController
    // （类级 @RequestMapping("/lib")），避免重复映射。
}
