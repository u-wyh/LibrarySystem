/**
 * 作用：信用分服务层，处理信用分计算、扣分、加分等业务逻辑
 */
package com.library.service;

import com.library.dao.CreditDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

@Service
public class CreditService {

    @Autowired
    private CreditDao creditDao;

    @Autowired
    private BorrowRuleService borrowRuleService;

    /**
     * 获取读者信用分信息
     */
    public Map<String, Object> getCreditInfo(long readerId) {
        Map<String, Object> creditInfo = creditDao.getCreditInfo(readerId);
        if (creditInfo == null) {
            // 初始化信用分，并确保等级与初始分数一致
            creditDao.initCredit(readerId);
            creditDao.updateCreditLevel(readerId);
            creditInfo = creditDao.getCreditInfo(readerId);
        } else {
            // 修复：修正已有用户的信用等级，确保与当前分数一致
            int score = ((Number) creditInfo.getOrDefault("creditScore", 100)).intValue();
            String level = (String) creditInfo.get("creditLevel");
            String expected = score >= 90 ? "特权" : (score < 60 ? "冻结" : "正常");
            if (!expected.equals(level)) {
                creditDao.updateCreditLevel(readerId);
                creditInfo = creditDao.getCreditInfo(readerId);
            }
        }
        return creditInfo;
    }

    /**
     * 初始化读者信用分
     */
    public void initCredit(long readerId) {
        creditDao.initCredit(readerId);
    }

    /**
     * 增加信用分（上限120）
     */
    @Transactional
    public boolean addCredit(long readerId, int delta, String reason) {
        Map<String, Object> creditInfo = getCreditInfo(readerId);
        int currentScore = ((Number) creditInfo.getOrDefault("creditScore", 100)).intValue();
        int newScore = Math.min(120, currentScore + delta);

        if (creditDao.setCredit(readerId, newScore, reason) > 0) {
            updateCreditLevel(readerId);
            return true;
        }
        return false;
    }

    /**
     * 扣减信用分（下限0）
     */
    @Transactional
    public boolean deductCredit(long readerId, int delta, String reason) {
        Map<String, Object> creditInfo = getCreditInfo(readerId);
        int currentScore = ((Number) creditInfo.getOrDefault("creditScore", 100)).intValue();
        int newScore = Math.max(0, currentScore - delta);

        if (creditDao.setCredit(readerId, newScore, reason) > 0) {
            updateCreditLevel(readerId);
            return true;
        }
        return false;
    }

    /**
     * 按时还书加分（+2分）
     */
    @Transactional
    public boolean onTimeReturn(long readerId) {
        return addCredit(readerId, 2, "按时还书") && creditDao.incrementReturned(readerId) > 0;
    }

    /**
     * 逾期还书扣分
     */
    @Transactional
    public boolean overdueReturn(long readerId, int overdueDays) {
        int delta;
        if (overdueDays <= 7) {
            delta = 5;
        } else if (overdueDays <= 30) {
            delta = 10;
        } else {
            delta = 20;
        }
        return deductCredit(readerId, delta, "逾期还书" + overdueDays + "天") && creditDao.incrementReturned(readerId) > 0;
    }

    /**
     * 遗失图书扣分
     */
    @Transactional
    public boolean lostBook(long readerId) {
        return deductCredit(readerId, 50, "遗失图书") && creditDao.incrementReturned(readerId) > 0;
    }

    /**
     * 借书时增加借阅次数
     */
    @Transactional
    public boolean onBorrow(long readerId) {
        return creditDao.incrementBorrowed(readerId) > 0;
    }

    /**
     * 增加罚金记录
     */
    public boolean addFineAmount(long readerId, double amount) {
        return creditDao.addFineAmount(readerId, amount) > 0;
    }

    /**
     * 更新信用等级
     */
    public boolean updateCreditLevel(long readerId) {
        return creditDao.updateCreditLevel(readerId) > 0;
    }

    /**
     * 获取所有读者的信用分信息
     */
    public List<Map<String, Object>> getAllCredits() {
        return creditDao.getAllCredits();
    }

    /**
     * 按等级和姓名/学号关键词过滤（内存过滤，避免对信用分表加 SQL 复杂度）
     */
    public List<Map<String, Object>> searchCredits(String level, String keyword) {
        List<Map<String, Object>> all = creditDao.getAllCredits();
        if (all == null) return new java.util.ArrayList<>();
        if ((level == null || level.trim().isEmpty())
                && (keyword == null || keyword.trim().isEmpty())) {
            return all;
        }
        String lv = level == null ? "" : level.trim();
        String kw = keyword == null ? "" : keyword.trim().toLowerCase();
        java.util.List<Map<String, Object>> filtered = new java.util.ArrayList<>();
        for (Map<String, Object> row : all) {
            if (!lv.isEmpty()) {
                Object cl = firstValue(row, "creditLevel", "credit_level");
                if (cl == null || !lv.equalsIgnoreCase(cl.toString())) continue;
            }
            if (!kw.isEmpty()) {
                String readerId = stringOf(firstValue(row, "readerId", "reader_id"));
                String name = stringOf(firstValue(row, "readerName", "reader_name"));
                String no   = stringOf(firstValue(row, "readerNo", "reader_no"));
                String type = stringOf(firstValue(row, "readerType", "reader_type"));
                String score = stringOf(firstValue(row, "creditScore", "credit_score"));
                String creditLevel = stringOf(firstValue(row, "creditLevel", "credit_level"));
                String haystack = (readerId + " " + name + " " + no + " " + type + " " + score + " " + creditLevel).toLowerCase();
                if (!haystack.contains(kw)) continue;
            }
            filtered.add(row);
        }
        return filtered;
    }

    private Object firstValue(Map<String, Object> row, String... keys) {
        if (row == null || keys == null) return null;
        for (String key : keys) {
            if (row.containsKey(key) && row.get(key) != null) {
                return row.get(key);
            }
        }
        return null;
    }

    private String stringOf(Object o) { return o == null ? "" : o.toString(); }

    /**
     * 检查读者是否达到该类型规则要求的最低信用分。
     */
    public boolean hasBorrowPermission(long readerId) {
        Map<String, Object> creditInfo = getCreditInfo(readerId);
        int creditScore = ((Number) creditInfo.getOrDefault("creditScore", 100)).intValue();
        return creditScore >= getMinCreditScore(readerId);
    }

    /**
     * 获取借阅上限。
     */
    public int getBorrowLimit(long readerId) {
        return borrowRuleService.getMaxBorrowCount(readerId);
    }

    /**
     * 获取借阅期限。
     */
    public int getBorrowDays(long readerId) {
        return borrowRuleService.getBorrowDays(readerId);
    }

    public int getMinCreditScore(long readerId) {
        return borrowRuleService.getMinCreditScore(readerId);
    }

    public java.math.BigDecimal getFinePerDay(long readerId) {
        return borrowRuleService.getFinePerDay(readerId);
    }
}
