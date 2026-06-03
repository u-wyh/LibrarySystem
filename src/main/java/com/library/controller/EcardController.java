/**
 * 作用：电子阅览证控制器。展示读者二维码卡片。
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.bean.ReaderInfo;
import com.library.service.ReaderInfoService;
import com.library.util.QRCodeUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpSession;

@Controller
public class EcardController {

    @Autowired
    private ReaderInfoService readerInfoService;

    @RequestMapping("/reader_ecard.html")
    public ModelAndView ecard(HttpSession session) {
        ModelAndView mv = new ModelAndView("reader_ecard");
        ReaderCard rc = (ReaderCard) session.getAttribute("readercard");
        if (rc == null) {
            return new ModelAndView("redirect:/login.html");
        }
        ReaderInfo info = readerInfoService.getReaderInfo(rc.getReaderId());
        mv.addObject("reader", info);
        mv.addObject("readerCard", rc);
        // 二维码内容：读者编号
        mv.addObject("qrBase64", QRCodeUtil.toBase64("READER:" + rc.getReaderId()));
        return mv;
    }
}
