/**
 * 作用：借阅 DAO 接口，声明借书登记、还书回写、借阅历史查询与导出查询操作。
 */
package com.library.dao;

import com.library.bean.Lend;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class LendDao {

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    private final static String NAMESPACE = "com.library.dao.LendDao.";

    /**
     * 获取读者当前未归还的借阅记录（用于计算逾期天数）
     */
    public Lend getActiveLend(final long book_id, final long reader_id) {
        Map<String, Object> map = new HashMap<>();
        map.put("book_id", book_id);
        map.put("reader_id", reader_id);
        return sqlSessionTemplate.selectOne(NAMESPACE + "getActiveLend", map);
    }

    /**
     * 根据流水号获取借阅记录
     */
    public Lend getLendBySerNum(final long ser_num) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getLendBySerNum", ser_num);
    }

    /**
     * 将指定图书库存加一，处理还书库存回补。
     */
    public int returnBookOne(final long book_id, long reader_id) {
        Map<String, Object> map = new HashMap<>();
        map.put("book_id", book_id);
        map.put("reader_id", reader_id);
        return sqlSessionTemplate.update(NAMESPACE + "returnBookOne", map);
    }

    public int returnBookBySerNum(final long ser_num, long reader_id) {
        Map<String, Object> map = new HashMap<>();
        map.put("ser_num", ser_num);
        map.put("reader_id", reader_id);
        return sqlSessionTemplate.update(NAMESPACE + "returnBookBySerNum", map);
    }

    /**
     * 插入一条新的借阅记录。
     */
    public int lendBookOne(final long book_id, final long reader_id) {
        Map<String, Object> map = new HashMap<>();
        map.put("book_id", book_id);
        map.put("reader_id", reader_id);
        return sqlSessionTemplate.insert(NAMESPACE + "lendBookOne", map);
    }

    /**
     * 查询全部借阅记录列表。
     */
    public ArrayList<Lend> lendList() {
        List<Lend> result = sqlSessionTemplate.selectList(NAMESPACE + "lendList");
        return (ArrayList<Lend>) result;
    }

    /**
     * 查询指定读者的借阅记录列表。
     */
    public ArrayList<Lend> myLendList(final long reader_id) {
        List<Lend> result = sqlSessionTemplate.selectList(NAMESPACE + "myLendList", reader_id);
        return (ArrayList<Lend>) result;
    }

    /**
     * 根据借阅流水号删除借阅记录。
     */
    public int deleteLend(final long ser_num) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteLend", ser_num);
    }

    /**
     * 统计读者当前在借数量（back_date is null）
     */
    public int countActiveBorrows(final long readerId) {
        Integer cnt = sqlSessionTemplate.selectOne(NAMESPACE + "countActiveBorrows", readerId);
        return cnt == null ? 0 : cnt;
    }

    /**
     * 多维条件查询读者借阅历史（时间/状态/书名）。
     */
    public ArrayList<Lend> searchMyLendList(final long readerId, final Map<String, Object> params) {
        Map<String, Object> map = new HashMap<>();
        map.put("readerId", readerId);
        map.put("keyword", wrapLike(params.get("keyword")));
        map.put("startDate", params.get("startDate"));
        map.put("endDate", params.get("endDate"));
        map.put("status", params.get("status"));
        List<Lend> result = sqlSessionTemplate.selectList(NAMESPACE + "searchMyLendList", map);
        return (ArrayList<Lend>) result;
    }

    /**
     * 读者当前逾期借阅。
     */
    public ArrayList<Lend> myOverdueLendList(final long readerId) {
        List<Lend> result = sqlSessionTemplate.selectList(NAMESPACE + "myOverdueLendList", readerId);
        return (ArrayList<Lend>) result;
    }

    /**
     * 馆员端全馆逾期借阅。
     */
    public ArrayList<Lend> allOverdueLendList() {
        List<Lend> result = sqlSessionTemplate.selectList(NAMESPACE + "allOverdueLendList");
        return (ArrayList<Lend>) result;
    }

    private String wrapLike(Object v) {
        if (v == null) return null;
        String s = v.toString().trim();
        return s.isEmpty() ? null : "%" + s + "%";
    }
}
