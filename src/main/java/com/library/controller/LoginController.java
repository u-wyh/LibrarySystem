/**
 * 作用：登录模块控制器，处理管理员/读者登录校验、退出登录和首页跳转。
 */
package com.library.controller;

import com.library.bean.Admin;
import com.library.bean.Librarian;
import com.library.bean.ReaderCard;
import com.library.bean.ReaderInfo;
import com.library.service.CreditService;
import com.library.service.LibrarianService;
import com.library.service.LoginService;
import com.library.service.ReaderCardService;
import com.library.service.ReaderInfoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;

@Controller
public class LoginController {

    private LoginService loginService;
    private ReaderInfoService readerInfoService;
    private ReaderCardService readerCardService;
    private CreditService creditService;
    private LibrarianService librarianService;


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
     * 注入信用分业务服务。
     */
    public void setCreditService(CreditService creditService) {
        this.creditService = creditService;
    }

    @Autowired
    public void setLibrarianService(LibrarianService librarianService) {
        this.librarianService = librarianService;
    }


    @RequestMapping(value = {"/", "/login.html"})
    /**
     * 跳转到登录页面。若已有登录会话，则回到对应首页，避免误访问登录页时清空会话。
     */
    public String toLogin(HttpServletRequest request) {
        if (request.getSession(false) != null) {
            if (request.getSession().getAttribute("admin") != null) {
                return "redirect:/admin_main.html";
            }
            if (request.getSession().getAttribute("librarian") != null) {
                return "redirect:/lib/main.html";
            }
            if (request.getSession().getAttribute("readercard") != null) {
                return "redirect:/reader_main.html";
            }
        }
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

    @RequestMapping("/api/sessionStatus")
    @ResponseBody
    public HashMap<String, Object> sessionStatus(HttpServletRequest request) {
        HashMap<String, Object> res = new HashMap<>();
        if (request.getSession(false) == null) {
            res.put("loggedIn", false);
            res.put("identity", "");
            return res;
        }
        if (request.getSession().getAttribute("admin") != null) {
            res.put("loggedIn", true);
            res.put("identity", "ADMIN");
        } else if (request.getSession().getAttribute("librarian") != null) {
            res.put("loggedIn", true);
            res.put("identity", "LIBRARIAN");
        } else if (request.getSession().getAttribute("readercard") != null) {
            res.put("loggedIn", true);
            res.put("identity", "READER");
        } else {
            res.put("loggedIn", false);
            res.put("identity", "");
        }
        return res;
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
        String account = request.getParameter("id");
        String passwd = request.getParameter("passwd");
        boolean isReader = loginService.hasMatchReader(id, passwd);
        boolean isAdmin = loginService.hasMatchAdmin(id, passwd);
        Librarian librarian = librarianService.login(account, passwd);
        HashMap<String, String> res = new HashMap<>();
        if (isAdmin) {
            Admin admin = loginService.findAdminByAdminId(id);
            HttpSession session = resetSession(request);
            session.setAttribute("admin", admin);
            // 设置角色ID到session
            if (admin.getRoleId() != null) {
                session.setAttribute("roleId", admin.getRoleId());
                session.setAttribute("roleName", admin.getRoleName());
            }
            res.put("stateCode", "1");
            res.put("msg", "管理员登陆成功！");
        } else if (librarian != null) {
            HttpSession session = resetSession(request);
            session.setAttribute("librarian", librarian);
            session.setAttribute("roleId", librarian.getRoleId());
            session.setAttribute("roleName", librarian.getRoleName());
            res.put("stateCode", "3");
            res.put("msg", "馆员登陆成功！");
        } else if (isReader) {
            ReaderCard readerCard = loginService.findReaderCardByReaderId(id);
            ReaderInfo readerInfo = readerInfoService.getReaderInfo(id);
            HttpSession session = resetSession(request);
            session.setAttribute("readercard", readerCard);
            // 设置角色ID到session
            if (readerInfo.getRoleId() != null) {
                session.setAttribute("roleId", readerInfo.getRoleId());
                session.setAttribute("roleName", readerInfo.getRoleName());
            }
            // 设置信用分到session，供 CreditInterceptor 使用
            java.util.Map<String, Object> creditInfo = creditService.getCreditInfo(id);
            if (creditInfo != null) {
                Object cs = creditInfo.getOrDefault("creditScore", creditInfo.get("credit_score"));
                if (cs instanceof Number) {
                    session.setAttribute("creditScore", ((Number) cs).intValue());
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

    private HttpSession resetSession(HttpServletRequest request) {
        HttpSession oldSession = request.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }
        return request.getSession(true);
    }

    @RequestMapping(value = "/api/registerReader", method = RequestMethod.POST)
    public @ResponseBody
    /**
     * 创建读者账号与借阅证（开放注册，无需白名单）。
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
        readerInfo.setReaderType("学生");

        long readerId = readerInfoService.addReaderInfo(readerInfo);
        if (readerId > 0) {
            readerInfo.setReaderId(readerId);
            if (readerCardService.addReaderCard(readerInfo, passwd)) {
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
