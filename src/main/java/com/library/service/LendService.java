/**
 * 作用：借阅业务服务层，处理借还书规则校验、库存联动和借阅记录查询导出。
 */
package com.library.service;

import com.library.bean.Lend;
import com.library.dao.LendDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;

@Service
public class LendService {
    @Autowired
    private LendDao lendDao;

    @Autowired
    private CreditService creditService;
    @Autowired
    private BookService bookService;

    /**
     * 根据图书编号和读者编号办理还书。
     * 注：库存归还由数据库触发器 trg_lend_update_back 自动处理。
     */
    public boolean returnBook(long bookId, long readerId){
        // 先查借阅记录获取借书日期，用于判断是否逾期
        Lend lend = lendDao.getActiveLend(bookId, readerId);
        if (lend == null) {
            return false;
        }
        boolean updated = lendDao.returnBookOne(bookId, readerId) > 0;
        if (!updated) {
            return false;
        }
        // 信用分处理：按时还书加分，逾期扣分
        handleReturnCredit(readerId, lend.getLendDate());
        bookService.invalidateBookCache(bookId);
        return true;
    }

    public boolean returnBookBySerNum(long serNum, long readerId) {
        // 先查借阅记录获取借书日期，用于判断是否逾期
        Lend lend = lendDao.getLendBySerNum(serNum);
        if (lend == null) {
            return false;
        }
        boolean updated = lendDao.returnBookBySerNum(serNum, readerId) > 0;
        if (!updated) {
            return false;
        }
        // 信用分处理：按时还书加分，逾期扣分
        handleReturnCredit(readerId, lend.getLendDate());
        bookService.invalidateBookCache(lend.getBookId());
        return true;
    }

    /**
     * 处理还书后的信用分调整
     */
    private void handleReturnCredit(long readerId, java.util.Date lendDate) {
        if (lendDate == null) return;
        int borrowDays = creditService.getBorrowDays(readerId);
        long diffMs = System.currentTimeMillis() - lendDate.getTime();
        int overdueDays = (int) (diffMs / (1000 * 60 * 60 * 24)) - borrowDays;
        if (overdueDays <= 0) {
            creditService.onTimeReturn(readerId);
        } else {
            java.math.BigDecimal fine = creditService.getFinePerDay(readerId)
                    .multiply(new java.math.BigDecimal(overdueDays));
            creditService.addFineAmount(readerId, fine.doubleValue());
            creditService.overdueReturn(readerId, overdueDays);
        }
    }

    /**
     * 根据图书编号和读者编号办理借书。
     * 注：库存扣减由数据库触发器 trg_lend_insert 自动处理。
     */
    public boolean lendBook(long bookId,long readerId){
        // 检查借阅权限（信用分 >= 60）
        if (!creditService.hasBorrowPermission(readerId)) {
            throw new IllegalStateException("您的借阅权限已被冻结（信用分低于" + creditService.getMinCreditScore(readerId) + "），请先缴纳罚款或归还逾期图书。");
        }
        // 检查借阅上限
        int activeCount = lendDao.countActiveBorrows(readerId);
        int borrowLimit = creditService.getBorrowLimit(readerId);
        if (activeCount >= borrowLimit) {
            throw new IllegalStateException("已达到借阅上限（" + borrowLimit + "本），请先归还图书再借阅。");
        }
        boolean ok = lendDao.lendBookOne(bookId, readerId) > 0;
        if (ok) {
            creditService.onBorrow(readerId);
            bookService.invalidateBookCache(bookId);
        }
        return ok;
    }

    /**
     * 获取全部借阅记录。
     */
    public ArrayList<Lend> lendList(){
        return lendDao.lendList();
    }
    /**
     * 获取指定读者的借阅记录。
     */
    public ArrayList<Lend> myLendList(long readerId){
        return lendDao.myLendList(readerId);
    }

    /**
     * 根据借阅流水号删除借阅记录。
     */
    public int deleteLend(long serNum) {
        return lendDao.deleteLend(serNum);
    }

    /**
     * 获取读者对某本书的未归还借阅记录。
     */
    public Lend getActiveLend(long bookId, long readerId) {
        return lendDao.getActiveLend(bookId, readerId);
    }

    /**
     * 多维条件检索读者借阅历史。
     *
     * @param keyword  书名/作者关键字
     * @param startDate 开始日期（yyyy-MM-dd），null 表示不限
     * @param endDate   结束日期（yyyy-MM-dd），null 表示不限
     * @param status    all/borrowed/returned/overdue
     */
    public ArrayList<Lend> searchMyLend(long readerId, String keyword, String startDate, String endDate, String status) {
        java.util.Map<String, Object> p = new java.util.HashMap<>();
        p.put("keyword", keyword);
        p.put("startDate", parseDate(startDate));
        p.put("endDate", parseEndDate(endDate));
        p.put("status", status == null || status.trim().isEmpty() ? null : status.trim());
        return lendDao.searchMyLendList(readerId, p);
    }

    public ArrayList<Lend> myOverdue(long readerId) {
        return lendDao.myOverdueLendList(readerId);
    }

    public ArrayList<Lend> allOverdue() {
        return lendDao.allOverdueLendList();
    }

    public java.math.BigDecimal calculateFine(Lend lend) {
        if (lend == null) {
            return java.math.BigDecimal.ZERO;
        }
        return lend.getFineAmount();
    }

    private java.util.Date parseDate(String s) {
        if (s == null || s.trim().isEmpty()) return null;
        try {
            return new java.text.SimpleDateFormat("yyyy-MM-dd").parse(s.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private java.util.Date parseEndDate(String s) {
        if (s == null || s.trim().isEmpty()) return null;
        try {
            return new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(s.trim() + " 23:59:59");
        } catch (Exception e) {
            return null;
        }
    }
}
