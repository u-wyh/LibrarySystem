/**
 * 作用：登录模块控制器，处理管理员/读者登录校验、退出登录和首页跳转。
 */
package com.library.controller;

import com.library.bean.Admin;
import com.library.bean.ReaderCard;
import com.library.bean.ReaderInfo;
import com.library.bean.RegisterQualification;
import com.library.service.CreditService;
import com.library.service.LoginService;
import com.library.service.ReaderCardService;
import com.library.service.ReaderInfoService;
import com.library.service.RegisterQualificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;

@Controller
public class LoginController {

    private LoginService loginService;
    private ReaderInfoService readerInfoService;
    private ReaderCardService readerCardService;
    private RegisterQualificationService registerQualificationService;
    private CreditService creditService;


    @Autowired
    /**
     * 注入登录业务服务。
     */
    public void setLoginService(LoginService loginService) {
        this.loginService = loginService;
    }

    @Autowired
    /**
     * 注入读者信息业务服务。
     */
    public void setReaderInfoService(ReaderInfoService readerInfoService) {
        this.readerInfoService = readerInfoService;
    }

    @Autowired
    /**
     * 注入读者借阅证业务服务。
     */
    public void setReaderCardService(ReaderCardService readerCardService) {
        this.readerCardService = readerCardService;
    }

    @Autowired
    /**
     * 注入注册资格业务服务。
     */
    public void setRegisterQualificationService(RegisterQualificationService registerQualificationService) {
        this.registerQualificationService = registerQualificationService;
    }

    @Autowired
    /**
     * 注入信用分业务服务。
     */
    public void setCreditService(CreditService creditService) {
        this.creditService = creditService;
    }


    @RequestMapping(value = {"/", "/login.html"})
    /**
     * 跳转到登录页面并清理旧会话。
     */
    public String toLogin(HttpServletRequest request) {
        request.getSession().invalidate();
        return "index";
    }

    @RequestMapping("/logout.html")
    /**
     * 退出登录并销毁当前会话。
     */
    public String logout(HttpServletRequest request) {
        request.getSession().invalidate();
        return "redirect:/login.html";
    }


    //负责处理loginCheck.html请求
    //请求参数会根据参数名称默认契约自动绑定到相应方法的入参中
    @RequestMapping(value = "/api/loginCheck", method = RequestMethod.POST)
    public @ResponseBody
    /**
     * 校验登录账号密码并写入登录身份会话。
     */
    Object loginCheck(HttpServletRequest request) {
        long id = Long.parseLong(request.getParameter("id"));
        String passwd = request.getParameter("passwd");
        boolean isReader = loginService.hasMatchReader(id, passwd);
        boolean isAdmin = loginService.hasMatchAdmin(id, passwd);
        HashMap<String, String> res = new HashMap<>();
        if (isAdmin) {
            Admin admin = loginService.findAdminByAdminId(id);
            request.getSession().setAttribute("admin", admin);
            // 设置角色ID到session
            if (admin.getRoleId() != null) {
                request.getSession().setAttribute("roleId", admin.getRoleId());
                request.getSession().setAttribute("roleName", admin.getRoleName());
            }
            res.put("stateCode", "1");
            res.put("msg", "管理员登陆成功！");
        } else if (isReader) {
            ReaderCard readerCard = loginService.findReaderCardByReaderId(id);
            ReaderInfo readerInfo = readerInfoService.getReaderInfo(id);
            request.getSession().setAttribute("readercard", readerCard);
            // 设置角色ID到session
            if (readerInfo.getRoleId() != null) {
                request.getSession().setAttribute("roleId", readerInfo.getRoleId());
                request.getSession().setAttribute("roleName", readerInfo.getRoleName());
            }
            // 设置信用分到session，供 CreditInterceptor 使用
            java.util.Map<String, Object> creditInfo = creditService.getCreditInfo(id);
            if (creditInfo != null) {
                Object cs = creditInfo.getOrDefault("creditScore", creditInfo.get("credit_score"));
                if (cs instanceof Number) {
                    request.getSession().setAttribute("creditScore", ((Number) cs).intValue());
                }
            }
            res.put("stateCode", "2");
            res.put("msg", "读者登陆成功！");
        } else {
            res.put("stateCode", "0");
            res.put("msg", "账号或密码错误！");
        }
        return res;
    }

    @RequestMapping(value = "/api/registerReader", method = RequestMethod.POST)
    public @ResponseBody
    /**
     * 校验注册资格后创建读者账号与借阅证。
     */
    Object registerReader(HttpServletRequest request) {
        HashMap<String, String> res = new HashMap<>();
        String name = request.getParameter("name");
        String sex = request.getParameter("sex");
        String birth = request.getParameter("birth");
        String address = request.getParameter("address");
        String readerNo = request.getParameter("readerNo");
        String passwd = request.getParameter("passwd");

        if (isEmpty(name) || isEmpty(sex) || isEmpty(birth) || isEmpty(address) || isEmpty(readerNo) || isEmpty(passwd)) {
            res.put("stateCode", "0");
            res.put("msg", "请完整填写注册信息！");
            return res;
        }

        // 检查注册资格
        RegisterQualification qualification = registerQualificationService.findByNameAndReaderNo(name, readerNo);
        if (qualification == null) {
            res.put("stateCode", "0");
            res.put("msg", "您没有注册资格，请联系管理员添加！");
            return res;
        }
        if (qualification.getStatus() == 1) {
            res.put("stateCode", "0");
            res.put("msg", "该资格已被使用，请勿重复注册！");
            return res;
        }

        Date birthDate;
        try {
            SimpleDateFormat df = new SimpleDateFormat("yyyy-MM-dd");
            birthDate = df.parse(birth);
        } catch (ParseException e) {
            res.put("stateCode", "0");
            res.put("msg", "生日格式错误，请使用yyyy-MM-dd！");
            return res;
        }

        ReaderInfo readerInfo = new ReaderInfo();
        readerInfo.setName(name);
        readerInfo.setSex(sex);
        readerInfo.setBirth(birthDate);
        readerInfo.setAddress(address);
        readerInfo.setReaderNo(readerNo);
        String readerType = qualification.getReaderType();
        readerInfo.setReaderType((readerType == null || readerType.trim().isEmpty()) ? "学生" : readerType.trim());

        long readerId = readerInfoService.addReaderInfo(readerInfo);
        if (readerId > 0) {
            readerInfo.setReaderId(readerId);
            if (readerCardService.addReaderCard(readerInfo, passwd)) {
                // 标记资格为已注册
                registerQualificationService.markAsRegistered(qualification.getId());
                res.put("stateCode", "1");
                res.put("msg", "注册成功！你的账号为：" + readerId);
                return res;
            }
        }

        res.put("stateCode", "0");
        res.put("msg", "注册失败，请稍后重试！");
        return res;
    }

    /**
     * 判断字符串是否为空或仅包含空白字符。
     */
    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    @RequestMapping("/admin_main.html")
    /**
     * 跳转到管理员主页。
     */
    public ModelAndView toAdminMain(HttpServletResponse response) {
        return new ModelAndView("admin_main");
    }

    @RequestMapping("/reader_main.html")
    /**
     * 跳转到读者主页（含阅读画像数据）。
     */
    public ModelAndView toReaderMain(HttpServletRequest request) {
        return new ModelAndView("redirect:/reader_home.html");
    }

    @RequestMapping("/admin_repasswd.html")
    /**
     * 打开管理员修改密码页面。
     */
    public ModelAndView reAdminPasswd() {
        return new ModelAndView("admin_repasswd");
    }

    @RequestMapping("/admin_repasswd_do")
    /**
     * 校验旧密码并提交管理员密码修改。
     */
    public String reAdminPasswdDo(HttpServletRequest request, String oldPasswd, String newPasswd, String reNewPasswd, RedirectAttributes redirectAttributes) {
        Admin admin = (Admin) request.getSession().getAttribute("admin");
        long id = admin.getAdminId();
        String password = loginService.getAdminPassword(id);
        if (password.equals(oldPasswd)) {
            if (loginService.adminRePassword(id, newPasswd)) {
                redirectAttributes.addFlashAttribute("succ", "密码修改成功！");
                return "redirect:/admin_repasswd.html";
            } else {
                redirectAttributes.addFlashAttribute("error", "密码修改失败！");
                return "redirect:/admin_repasswd.html";
            }
        } else {
            redirectAttributes.addFlashAttribute("error", "旧密码错误！");
            return "redirect:/admin_repasswd.html";
        }
    }

    @RequestMapping("/reader_repasswd.html")
    /**
     * 打开读者修改密码页面。
     */
    public ModelAndView reReaderPasswd() {
        return new ModelAndView("reader_repasswd");
    }

    @RequestMapping("/reader_repasswd_do")
    /**
     * 校验旧密码并提交读者密码修改。
     */
    public String reReaderPasswdDo(HttpServletRequest request, String oldPasswd, String newPasswd, String reNewPasswd, RedirectAttributes redirectAttributes) {
        ReaderCard reader = (ReaderCard) request.getSession().getAttribute("readercard");
        long id = reader.getReaderId();
        String password = loginService.getReaderPassword(id);
        if (password.equals(oldPasswd)) {
            if (loginService.readerRePassword(id, newPasswd)) {
                redirectAttributes.addFlashAttribute("succ", "密码修改成功！");
                return "redirect:/reader_repasswd.html";
            } else {
                redirectAttributes.addFlashAttribute("error", "密码修改失败！");
                return "redirect:/reader_repasswd.html";
            }
        } else {
            redirectAttributes.addFlashAttribute("error", "旧密码错误！");
            return "redirect:/reader_repasswd.html";
        }
    }

    //配置404页面
    @RequestMapping("*")
    /**
     * 处理未匹配路由并返回404页面。
     */
    public String notFind() {
        return "404";
    }

}
