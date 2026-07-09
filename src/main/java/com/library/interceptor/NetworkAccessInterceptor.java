/**
 * 作用：按客户端 IP 网段限制访问，支持 IPv4 CIDR 配置。
 */
package com.library.interceptor;

import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.List;

public class NetworkAccessInterceptor implements HandlerInterceptor {

    private boolean enabled = true;
    private boolean trustProxyHeader = false;
    private final List<CidrBlock> allowedBlocks = new ArrayList<>();

    public void setEnabled(boolean enabled) {
        this.enabled = enabled;
    }

    public void setTrustProxyHeader(boolean trustProxyHeader) {
        this.trustProxyHeader = trustProxyHeader;
    }

    public void setAllowedCidrs(String allowedCidrs) {
        allowedBlocks.clear();
        if (allowedCidrs == null || allowedCidrs.trim().isEmpty()) {
            return;
        }
        String[] parts = allowedCidrs.split(",");
        for (String part : parts) {
            CidrBlock block = CidrBlock.parse(part.trim());
            if (block != null) {
                allowedBlocks.add(block);
            }
        }
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        if (!enabled || allowedBlocks.isEmpty()) {
            return true;
        }

        String clientIp = resolveClientIp(request);
        if (isIpv6Loopback(clientIp)) {
            return true;
        }

        Long ipValue = ipv4ToLong(clientIp);
        if (ipValue == null) {
            deny(request, response, clientIp);
            return false;
        }

        for (CidrBlock block : allowedBlocks) {
            if (block.contains(ipValue)) {
                return true;
            }
        }

        deny(request, response, clientIp);
        return false;
    }

    private String resolveClientIp(HttpServletRequest request) {
        if (trustProxyHeader) {
            String forwardedFor = request.getHeader("X-Forwarded-For");
            if (forwardedFor != null && !forwardedFor.trim().isEmpty()) {
                return forwardedFor.split(",")[0].trim();
            }
            String realIp = request.getHeader("X-Real-IP");
            if (realIp != null && !realIp.trim().isEmpty()) {
                return realIp.trim();
            }
        }
        return request.getRemoteAddr();
    }

    private void deny(HttpServletRequest request, HttpServletResponse response, String clientIp) throws Exception {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        request.setAttribute("error", "当前网络不在允许访问范围内：" + clientIp);
        request.getRequestDispatcher("/WEB-INF/jsp/403.jsp").forward(request, response);
    }

    private boolean isIpv6Loopback(String ip) {
        return "::1".equals(ip) || "0:0:0:0:0:0:0:1".equals(ip);
    }

    private static Long ipv4ToLong(String ip) {
        if (ip == null) {
            return null;
        }
        String[] parts = ip.trim().split("\\.");
        if (parts.length != 4) {
            return null;
        }
        long value = 0;
        for (String part : parts) {
            try {
                int octet = Integer.parseInt(part);
                if (octet < 0 || octet > 255) {
                    return null;
                }
                value = (value << 8) | octet;
            } catch (NumberFormatException e) {
                return null;
            }
        }
        return value;
    }

    @Override
    public void postHandle(HttpServletRequest request, HttpServletResponse response, Object handler,
                           ModelAndView modelAndView) throws Exception {
    }

    @Override
    public void afterCompletion(HttpServletRequest request, HttpServletResponse response, Object handler,
                                Exception ex) throws Exception {
    }

    private static class CidrBlock {
        private final long network;
        private final long mask;

        private CidrBlock(long network, long mask) {
            this.network = network;
            this.mask = mask;
        }

        private static CidrBlock parse(String text) {
            if (text == null || text.isEmpty()) {
                return null;
            }
            String ipPart = text;
            int prefix = 32;
            if (text.contains("/")) {
                String[] parts = text.split("/");
                if (parts.length != 2) {
                    return null;
                }
                ipPart = parts[0].trim();
                try {
                    prefix = Integer.parseInt(parts[1].trim());
                } catch (NumberFormatException e) {
                    return null;
                }
            }
            if (prefix < 0 || prefix > 32) {
                return null;
            }
            Long ipValue = ipv4ToLong(ipPart);
            if (ipValue == null) {
                return null;
            }
            long mask = prefix == 0 ? 0 : (0xFFFFFFFFL << (32 - prefix)) & 0xFFFFFFFFL;
            return new CidrBlock(ipValue & mask, mask);
        }

        private boolean contains(long ipValue) {
            return (ipValue & mask) == network;
        }
    }
}
