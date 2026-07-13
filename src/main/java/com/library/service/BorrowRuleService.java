/**
 * 作用：借阅规则服务层，向借书、预约、逾期计算等业务提供统一规则。
 */
package com.library.service;

import com.library.bean.BorrowRule;
import com.library.dao.BorrowRuleDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

@Service
public class BorrowRuleService {

    @Autowired
    private BorrowRuleDao borrowRuleDao;

    public List<BorrowRule> listAll() {
        return borrowRuleDao.listAll();
    }

    public BorrowRule getRuleForReader(long readerId) {
        BorrowRule rule = borrowRuleDao.getByReaderId(readerId);
        if (rule != null) {
            return rule;
        }
        rule = borrowRuleDao.getByReaderType("学生");
        return rule == null ? defaultStudentRule() : rule;
    }

    public int getMaxBorrowCount(long readerId) {
        return getRuleForReader(readerId).getMaxBorrowCount();
    }

    public int getBorrowDays(long readerId) {
        return getRuleForReader(readerId).getBorrowDays();
    }

    public BigDecimal getFinePerDay(long readerId) {
        return getRuleForReader(readerId).getFinePerDay();
    }

    public int getMinCreditScore(long readerId) {
        return getRuleForReader(readerId).getMinCreditScore();
    }

    public boolean updateRule(BorrowRule rule) {
        normalize(rule);
        return borrowRuleDao.updateRule(rule) > 0;
    }

    private void normalize(BorrowRule rule) {
        if (rule.getMaxBorrowCount() < 1) {
            rule.setMaxBorrowCount(1);
        }
        if (rule.getBorrowDays() < 1) {
            rule.setBorrowDays(1);
        }
        if (rule.getFinePerDay().compareTo(BigDecimal.ZERO) < 0) {
            rule.setFinePerDay(BigDecimal.ZERO);
        }
        if (rule.getMinCreditScore() < 0) {
            rule.setMinCreditScore(0);
        }
        if (rule.getMinCreditScore() > 120) {
            rule.setMinCreditScore(120);
        }
        rule.setEnabled(1);
    }

    private BorrowRule defaultStudentRule() {
        BorrowRule rule = new BorrowRule();
        rule.setReaderType("学生");
        rule.setMaxBorrowCount(5);
        rule.setBorrowDays(30);
        rule.setFinePerDay(new BigDecimal("0.50"));
        rule.setMinCreditScore(60);
        rule.setEnabled(1);
        return rule;
    }
}
