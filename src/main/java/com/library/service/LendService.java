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

}
