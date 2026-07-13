/**
 * 作用：信用分拦截器，检查读者是否达到借阅规则要求的最低信用分
 */
package com.library.interceptor;

import com.library.service.CreditService;

import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

public class CreditInterceptor implements HandlerInterceptor {

    /**
     * 需要检查信用分的URL列表
     */
    private static final List<String> CREDIT_CHECK_URLS = Arrays.asList(
        "/lendbook.html",        // 借书
        "/reservation/add.html"  // 预约
    );

    private CreditService creditService;

    public void setCreditService(CreditService creditService) {
        this.creditService = creditService;
    }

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
        Long readerId = null;
        Object readerCard = session.getAttribute("readercard");
        if (readerCard instanceof com.library.bean.ReaderCard) {
            readerId = ((com.library.bean.ReaderCard) readerCard).getReaderId();
        }

        // 无法获取读者ID，放行
        if (readerId == null) {
            return true;
        }

        // 优先从session获取信用分（登录时设置），如果不存在则实时查询
        Integer creditScore = (Integer) session.getAttribute("creditScore");
        if (creditScore == null && creditService != null) {
            Map<String, Object> creditInfo = creditService.getCreditInfo(readerId);
            if (creditInfo != null) {
                Object cs = creditInfo.getOrDefault("creditScore", creditInfo.get("credit_score"));
                if (cs instanceof Number) {
                    creditScore = ((Number) cs).intValue();
                    session.setAttribute("creditScore", creditScore);
                }
            }
        }

        // 仍无法获取信用分，放行
        if (creditScore == null) {
            return true;
        }

        int minCreditScore = creditService == null ? 60 : creditService.getMinCreditScore(readerId);
        if (creditScore < minCreditScore) {
            request.setAttribute("error", "您的借阅权限已被冻结（信用分低于" + minCreditScore + "），请先缴纳罚款或归还逾期图书。");
            if (creditService != null) {
                Map<String, Object> creditInfo = creditService.getCreditInfo(readerId);
                request.setAttribute("credit", creditInfo);
                request.setAttribute("minCreditScore", minCreditScore);
                request.setAttribute("finePerDay", creditService.getFinePerDay(readerId));
                request.setAttribute("borrowLimit", creditService.getBorrowLimit(readerId));
                request.setAttribute("borrowDays", creditService.getBorrowDays(readerId));
                request.setAttribute("hasPermission", false);
                request.setAttribute("isPrivileged", creditScore >= 90);
            }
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
