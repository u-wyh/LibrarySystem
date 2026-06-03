/**
 * 作用：信用分拦截器，检查读者是否被冻结（信用分<60）
 */
package com.library.interceptor;

import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.Arrays;
import java.util.List;

public class CreditInterceptor implements HandlerInterceptor {

    /**
     * 需要检查信用分的URL列表
     */
    private static final List<String> CREDIT_CHECK_URLS = Arrays.asList(
        "/lendbook.html",        // 借书
        "/reservation/add.html"  // 预约
    );

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        String uri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = uri.substring(contextPath.length());

        // 检查是否需要验证信用分
        if (!CREDIT_CHECK_URLS.contains(path)) {
            return true;
        }

        HttpSession session = request.getSession();
        Integer creditScore = (Integer) session.getAttribute("creditScore");

        // 没有信用分信息，放行（可能是管理员或馆员）
        if (creditScore == null) {
            return true;
        }

        // 信用分<60，被冻结
        if (creditScore < 60) {
            request.setAttribute("error", "您的借阅权限已被冻结（信用分低于60），请先缴纳罚款或归还逾期图书。");
            request.getRequestDispatcher("/WEB-INF/jsp/reader_credit.jsp").forward(request, response);
            return false;
        }

        return true;
    }

    @Override
    public void postHandle(HttpServletRequest request, HttpServletResponse response, Object handler, org.springframework.web.servlet.ModelAndView modelAndView) throws Exception {
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler, Exception ex) throws Exception {
    }
}