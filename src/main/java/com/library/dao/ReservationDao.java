/**
 * 作用：图书预约排队数据访问层。
 */
package com.library.dao;

import com.library.bean.BookReservation;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class ReservationDao {

    private final static String NAMESPACE = "com.library.dao.ReservationDao.";
    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public int addReservation(BookReservation r) {
        return sqlSessionTemplate.insert(NAMESPACE + "addReservation", r);
    }

    public List<BookReservation> listByReader(long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listByReader", readerId);
    }

    public List<BookReservation> listByStatus(String status) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listByStatus", status);
    }

    public BookReservation getById(long resvId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getById", resvId);
    }

    public int cancel(long resvId) {
        return sqlSessionTemplate.update(NAMESPACE + "cancel", resvId);
    }

    public int updateStatus(Map<String, Object> p) {
        return sqlSessionTemplate.update(NAMESPACE + "updateStatus", p);
    }

    public int nextQueueNo(long bookId) {
        Integer n = sqlSessionTemplate.selectOne(NAMESPACE + "nextQueueNo", bookId);
        return n == null ? 1 : n + 1;
    }

    public int expireOverdueReservations() {
        return sqlSessionTemplate.update(NAMESPACE + "expireOverdueReservations");
    }

    public BookReservation firstInQueue(long bookId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "firstInQueue", bookId);
    }

    public List<BookReservation> listAll() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listAll");
    }

    public Map<String, Object> reservationStats() {
        return sqlSessionTemplate.selectOne(NAMESPACE + "reservationStats");
    }

    public Map<String, Object> callConfirmPickup(long resvId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "callConfirmPickup", resvId);
    }
}
