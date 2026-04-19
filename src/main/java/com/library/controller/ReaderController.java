/**
 * 作用：读者管理控制器，处理读者新增、修改、删除、查询与资料维护请求。
 */
package com.library.controller;

import com.library.bean.ReaderCard;
import com.library.bean.ReaderInfo;
import com.library.service.BatchDataService;
import com.library.service.LoginService;
import com.library.service.ReaderCardService;
import com.library.service.ReaderInfoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;

@Controller
public class ReaderController {
    @Autowired
    private ReaderInfoService readerInfoService;

    @Autowired
    private LoginService loginService;

    @Autowired
    private ReaderCardService readerCardService;

    @Autowired
    private BatchDataService batchDataService;

    /**
     * 组装读者信息对象，用于新增或编辑提交。
     */
    private ReaderInfo getReaderInfo(long readerId, String name, String sex, String birth, String address, String readerNo, String readerType) {
        ReaderInfo readerInfo = new ReaderInfo();
        Date date = new Date();
        try {
            SimpleDateFormat df = new SimpleDateFormat("yyyy-MM-dd");
            date = df.parse(birth);
        } catch (ParseException e) {
            e.printStackTrace();
        }
        readerInfo.setAddress(address);
        readerInfo.setName(name);
        readerInfo.setReaderId(readerId);
        readerInfo.setReaderNo(readerNo);
        readerInfo.setSex(sex);
        readerInfo.setBirth(date);
        if (readerType == null || readerType.trim().isEmpty()) {
            readerInfo.setReaderType("学生");
        } else {
            readerInfo.setReaderType(readerType.trim());
        }
        return readerInfo;
    }

    /**
     * 按读者类型校验学号或工号格式。
     */
    private boolean isValidReaderNo(String readerNo, String readerType) {
        if (readerNo == null) {
            return false;
        }
        String normalizedType = (readerType == null || readerType.trim().isEmpty()) ? "学生" : readerType.trim();
        if ("老师".equals(normalizedType)) {
            return readerNo.matches("^1\\d{7}$");
        }
        return readerNo.matches("^0\\d{7}$");
    }

    @RequestMapping("allreaders.html")
    /**
     * 加载管理员端读者列表页面。
     */
    public ModelAndView allBooks() {
        ArrayList<ReaderInfo> readers = readerInfoService.readerInfos();
        ModelAndView modelAndView = new ModelAndView("admin_readers");
        modelAndView.addObject("readers", readers);
        return modelAndView;
    }

    @RequestMapping("reader_delete.html")
    /**
     * 删除读者信息及对应借阅证。
     */
    public String readerDelete(HttpServletRequest request, RedirectAttributes redirectAttributes) {
        long readerId = Long.parseLong(request.getParameter("readerId"));
        if (readerInfoService.deleteReaderInfo(readerId) && readerCardService.deleteReaderCard(readerId)) {
            redirectAttributes.addFlashAttribute("succ", "删除成功");
        } else {
            redirectAttributes.addFlashAttribute("error", "删除失败");
        }
        return "redirect:/allreaders.html";
    }

    @RequestMapping("/reader_info.html")
    /**
     * 加载当前登录读者的个人信息页面。
     */
    public ModelAndView toReaderInfo(HttpServletRequest request) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            ModelAndView modelAndView = new ModelAndView("redirect:/login.html");
            modelAndView.addObject("error", "请先登录");
            return modelAndView;
        }
        ReaderInfo readerInfo = readerInfoService.getReaderInfo(readerCard.getReaderId());
        ModelAndView modelAndView = new ModelAndView("reader_info");
        modelAndView.addObject("readerinfo", readerInfo);
        return modelAndView;
    }

    @RequestMapping("reader_edit.html")
    /**
     * 根据读者编号加载并打开读者编辑页面。
     */
    public ModelAndView readerInfoEdit(HttpServletRequest request) {
        long readerId = Long.parseLong(request.getParameter("readerId"));
        ReaderInfo readerInfo = readerInfoService.getReaderInfo(readerId);
        ModelAndView modelAndView = new ModelAndView("admin_reader_edit");
        modelAndView.addObject("readerInfo", readerInfo);
        return modelAndView;
    }

    @RequestMapping("reader_edit_do.html")
    /**
     * 提交管理员端读者信息修改。
     */
    public String readerInfoEditDo(HttpServletRequest request, String name, String sex, String birth, String address, String readerNo, String readerType, RedirectAttributes redirectAttributes) {
        long readerId = Long.parseLong(request.getParameter("readerId"));
        if (!isValidReaderNo(readerNo, readerType)) {
            redirectAttributes.addFlashAttribute("error", "学号/工号格式不正确：8位数字，学生0开头，老师1开头");
            return "redirect:/reader_edit.html?readerId=" + readerId;
        }
        ReaderInfo readerInfo = getReaderInfo(readerId, name, sex, birth, address, readerNo, readerType);
        if (readerInfoService.editReaderInfo(readerInfo) && readerInfoService.editReaderCard(readerInfo)) {
            redirectAttributes.addFlashAttribute("succ", "读者信息修改成功");
        } else {
            redirectAttributes.addFlashAttribute("error", "读者信息修改失败");
        }
        return "redirect:/allreaders.html";
    }

    @RequestMapping("reader_add.html")
    /**
     * 打开管理员端新增读者页面。
     */
    public ModelAndView readerInfoAdd() {
        return new ModelAndView("admin_reader_add");
    }

    @RequestMapping(value = "reader_import.html", method = RequestMethod.POST)
    /**
     * 接收上传文件并批量导入读者数据。
     */
    public String readerImport(@RequestParam("file") MultipartFile file, RedirectAttributes redirectAttributes) {
        BatchDataService.ImportReport report = batchDataService.importReaders(file);
        if (report.getSuccess() > 0) {
            redirectAttributes.addFlashAttribute("succ", "读者导入完成，总计" + report.getTotal() + "条，成功" + report.getSuccess() + "条，失败" + report.getFail() + "条");
        } else {
            redirectAttributes.addFlashAttribute("error", "读者导入失败：" + (report.getErrors().isEmpty() ? "请检查文件格式" : report.getErrors().get(0)));
        }
        if (!report.getErrors().isEmpty()) {
            redirectAttributes.addFlashAttribute("errorDetail", report.getErrors());
        }
        return "redirect:/allreaders.html";
    }

    @RequestMapping("reader_add_do.html")
    /**
     * 新增读者信息并创建借阅证账号。
     */
    public String readerInfoAddDo(String name, String sex, String birth, String address, String readerNo, String readerType, String password, RedirectAttributes redirectAttributes) {
        if (!isValidReaderNo(readerNo, readerType)) {
            redirectAttributes.addFlashAttribute("error", "学号/工号格式不正确：8位数字，学生0开头，老师1开头");
            return "redirect:/reader_add.html";
        }
        ReaderInfo readerInfo = getReaderInfo(0, name, sex, birth, address, readerNo, readerType);
        long readerId = readerInfoService.addReaderInfo(readerInfo);
        readerInfo.setReaderId(readerId);
        if (readerId > 0 && readerCardService.addReaderCard(readerInfo, password)) {
            redirectAttributes.addFlashAttribute("succ", "添加读者成功");
        } else {
            redirectAttributes.addFlashAttribute("error", "添加读者失败");
        }
        return "redirect:/allreaders.html";
    }

    @RequestMapping("reader_info_edit.html")
    /**
     * 加载读者端个人信息编辑页面。
     */
    public ModelAndView readerInfoEditReader(HttpServletRequest request) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            ModelAndView modelAndView = new ModelAndView("redirect:/login.html");
            modelAndView.addObject("error", "请先登录");
            return modelAndView;
        }
        ReaderInfo readerInfo = readerInfoService.getReaderInfo(readerCard.getReaderId());
        ModelAndView modelAndView = new ModelAndView("reader_info_edit");
        modelAndView.addObject("readerinfo", readerInfo);
        return modelAndView;
    }

    @RequestMapping("reader_edit_do_r.html")
    /**
     * 提交读者端个人信息修改并刷新会话。
     */
    public String readerInfoEditDoReader(HttpServletRequest request, String name, String sex, String birth, String address, String readerNo, RedirectAttributes redirectAttributes) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            redirectAttributes.addFlashAttribute("error", "请先登录");
            return "redirect:/login.html";
        }
        ReaderInfo current = readerInfoService.getReaderInfo(readerCard.getReaderId());
        String readerType = current == null ? "学生" : current.getReaderType();
        if (!isValidReaderNo(readerNo, readerType)) {
            redirectAttributes.addFlashAttribute("error", "学号/工号格式不正确：8位数字，学生0开头，老师1开头");
            return "redirect:/reader_info_edit.html";
        }
        ReaderInfo readerInfo = getReaderInfo(readerCard.getReaderId(), name, sex, birth, address, readerNo, readerType);
        if (readerInfoService.editReaderInfo(readerInfo) && readerInfoService.editReaderCard(readerInfo)) {
            ReaderCard readerCardNew = loginService.findReaderCardByReaderId(readerCard.getReaderId());
            request.getSession().setAttribute("readercard", readerCardNew);
            redirectAttributes.addFlashAttribute("succ", "信息修改成功");
        } else {
            redirectAttributes.addFlashAttribute("error", "信息修改失败");
        }
        return "redirect:/reader_info.html";
    }
}
