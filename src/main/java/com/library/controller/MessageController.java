/**
 * 作用：消息盒子控制器。
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.service.MessageService;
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
public class MessageController {

    @Autowired
    private MessageService messageService;

    @RequestMapping("/reader_messages.html")
    public ModelAndView list(@RequestParam(value = "type", required = false) String type, HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_messages");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        String t = (type == null || type.isEmpty()) ? "all" : type;
        mv.addObject("messages", messageService.listByReader(rc.getReaderId(), t));
        mv.addObject("type", t);
        mv.addObject("unread", messageService.unreadCount(rc.getReaderId()));
        return mv;
    }

    @RequestMapping("/reader_message_read.html")
    public String markRead(@RequestParam("msgId") long msgId, RedirectAttributes ra) {
        if (messageService.markRead(msgId)) {
            ra.addFlashAttribute("succ", "已标记为已读");
        }
        return "redirect:/reader_messages.html";
    }

    @RequestMapping("/reader_message_read_all.html")
    public String markAllRead(HttpSession session, RedirectAttributes ra) {
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) return "redirect:/login.html";
        messageService.markAllRead(rc.getReaderId());
        ra.addFlashAttribute("succ", "已全部标记为已读");
        return "redirect:/reader_messages.html";
    }

    @RequestMapping("/reader_message_delete.html")
    public String delete(@RequestParam("msgId") long msgId, RedirectAttributes ra) {
        if (messageService.deleteOne(msgId)) {
            ra.addFlashAttribute("succ", "已删除");
        }
        return "redirect:/reader_messages.html";
    }

    @RequestMapping("/api/unread_count.html")
    @ResponseBody
    public Map<String, Object> unreadCount(HttpSession session) {
        Map<String, Object> res = new HashMap<>();
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            res.put("count", 0);
            res.put("loggedIn", false);
            return res;
        }
        res.put("count", messageService.unreadCount(rc.getReaderId()));
        res.put("loggedIn", true);
        return res;
    }
}
