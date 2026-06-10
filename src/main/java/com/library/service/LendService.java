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

    /**
     * 根据图书编号和读者编号办理还书。
     * 注：库存归还由数据库触发器 trg_lend_update_back 自动处理。
     */
    public boolean returnBook(long bookId, long readerId){
        return lendDao.returnBookOne(bookId, readerId) > 0;
    }

    public boolean returnBookBySerNum(long serNum, long readerId) {
        return lendDao.returnBookBySerNum(serNum, readerId) > 0;
    }

    /**
     * 根据图书编号和读者编号办理借书。
     * 注：库存扣减由数据库触发器 trg_lend_insert 自动处理。
     */
    public boolean lendBook(long bookId,long readerId){
        return lendDao.lendBookOne(bookId, readerId) > 0;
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
