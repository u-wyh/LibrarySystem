package com.library.controller;

import com.library.bean.RegisterQualification;
import com.library.service.BatchDataService;
import com.library.service.RegisterQualificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;

@Controller
public class RegisterQualificationController {

    @Autowired
    private RegisterQualificationService registerQualificationService;

    @Autowired
    private BatchDataService batchDataService;

    @RequestMapping("/register_qualification.html")
    public ModelAndView qualificationList() {
        List<RegisterQualification> list = registerQualificationService.getAllQualifications();
        int availableCount = 0;
        int usedCount = 0;
        for (RegisterQualification q : list) {
            if (q.getStatus() == 0) {
                availableCount++;
            } else {
                usedCount++;
            }
        }
        ModelAndView mv = new ModelAndView("admin_register_qualification");
        mv.addObject("list", list);
        mv.addObject("availableCount", availableCount);
        mv.addObject("usedCount", usedCount);
        return mv;
    }

    @RequestMapping(value = "/register_qualification_add.html", method = RequestMethod.POST)
    public String addQualification(String name, String readerNo, String readerType, RedirectAttributes redirectAttributes) {
        if (isBlank(name) || isBlank(readerNo) || isBlank(readerType)) {
            redirectAttributes.addFlashAttribute("error", "姓名、学号/工号、读者类型不能为空");
            return "redirect:/register_qualification.html";
        }

        String type = normalizeReaderType(readerType);
        String no = readerNo.trim();
        if (!isValidReaderNo(no, type)) {
            redirectAttributes.addFlashAttribute("error", "学号/工号格式不正确：8位数字，学生0开头，老师1开头");
            return "redirect:/register_qualification.html";
        }

        RegisterQualification existing = registerQualificationService.findByNameAndReaderNo(name.trim(), no);
        if (existing != null) {
            redirectAttributes.addFlashAttribute("error", "该白名单记录已存在");
            return "redirect:/register_qualification.html";
        }

        RegisterQualification q = new RegisterQualification();
        q.setName(name.trim());
        q.setReaderNo(no);
        q.setReaderType(type);
        q.setStatus(0);

        if (registerQualificationService.addQualification(q)) {
            redirectAttributes.addFlashAttribute("succ", "添加白名单成功");
        } else {
            redirectAttributes.addFlashAttribute("error", "添加白名单失败");
        }
        return "redirect:/register_qualification.html";
    }

    @RequestMapping("/register_qualification_delete.html")
    public String deleteQualification(@RequestParam("id") long id, RedirectAttributes redirectAttributes) {
        if (registerQualificationService.deleteQualification(id)) {
            redirectAttributes.addFlashAttribute("succ", "删除成功");
        } else {
            redirectAttributes.addFlashAttribute("error", "删除失败");
        }
        return "redirect:/register_qualification.html";
    }

    @RequestMapping("/register_qualification_enable.html")
    public String enableQualification(@RequestParam("id") long id, RedirectAttributes redirectAttributes) {
        if (registerQualificationService.markAsUnused(id)) {
            redirectAttributes.addFlashAttribute("succ", "已设为可注册");
        } else {
            redirectAttributes.addFlashAttribute("error", "设置失败");
        }
        return "redirect:/register_qualification.html";
    }

    @RequestMapping(value = "/register_qualification_import.html", method = RequestMethod.POST)
    public String importQualifications(@RequestParam("file") MultipartFile file, RedirectAttributes redirectAttributes) {
        BatchDataService.ImportReport report = batchDataService.importQualifications(file);
        if (report.getSuccess() > 0) {
            redirectAttributes.addFlashAttribute("succ", "白名单导入完成，总计" + report.getTotal() + "条，成功" + report.getSuccess() + "条，失败" + report.getFail() + "条");
        } else {
            redirectAttributes.addFlashAttribute("error", "白名单导入失败：" + (report.getErrors().isEmpty() ? "请检查文件格式" : report.getErrors().get(0)));
        }
        if (!report.getErrors().isEmpty()) {
            redirectAttributes.addFlashAttribute("errorDetail", report.getErrors());
        }
        return "redirect:/register_qualification.html";
    }

    @RequestMapping("/register_qualification_export.html")
    public void exportQualifications(HttpServletResponse response) throws IOException {
        String fileName = URLEncoder.encode("register_qualification.csv", "UTF-8").replaceAll("\\+", "%20");
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + fileName);
        batchDataService.exportQualificationCsv(response.getOutputStream());
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String normalizeReaderType(String readerType) {
        if (readerType == null) {
            return "学生";
        }
        String t = readerType.trim();
        if ("老师".equals(t) || "鑰佸笀".equals(t)) {
            return "老师";
        }
        return "学生";
    }

    private boolean isValidReaderNo(String readerNo, String readerType) {
        if (readerNo == null) {
            return false;
        }
        if ("老师".equals(readerType)) {
            return readerNo.matches("^1\\d{7}$");
        }
        return readerNo.matches("^0\\d{7}$");
    }
}
