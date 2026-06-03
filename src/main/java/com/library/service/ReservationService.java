/**
 * 作用：图书预约服务层。处理读者预约、馆员确认、过期清理。
 */
package com.library.service;

import com.library.bean.Book;
import com.library.bean.BookReservation;
import com.library.dao.BookDao;
import com.library.dao.ReservationDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class ReservationService {

    @Autowired
    private ReservationDao reservationDao;
    @Autowired
    private BookDao bookDao;
    @Autowired
    private CreditService creditService;

    /**
     * 读者发起预约。
     * 校验：图书存在、全部借出、读者未在排队中、未借过此书、信用分≥60、每人每书只允许一单。
     */
    @Transactional
    public Map<String, Object> reserve(long readerId, long bookId) {
        Map<String, Object> res = new HashMap<>();
        res.put("ok", false);

        Book book = bookDao.getBook(bookId);
        if (book == null) {
            res.put("msg", "图书不存在");
            return res;
        }
        if (book.getNumber() > 0) {
            res.put("msg", "该书尚有在馆副本，无需预约");
            return res;
        }
        if (!creditService.hasBorrowPermission(readerId)) {
            res.put("msg", "您的信用分已被冻结，无法预约");
            return res;
        }
        // 校验是否已存在未结束的预约
        List<BookReservation> existing = reservationDao.listByReader(readerId);
        for (BookReservation r : existing) {
            if (r.getBookId().equals(bookId) && ("排队中".equals(r.getStatus()) || "已锁定".equals(r.getStatus()))) {
                res.put("msg", "您已预约过此书");
                return res;
            }
        }

        BookReservation reservation = new BookReservation();
        reservation.setBookId(bookId);
        reservation.setReaderId(readerId);
        reservation.setStatus("排队中");
        reservation.setQueueNo(reservationDao.nextQueueNo(bookId));
        reservationDao.addReservation(reservation);

        res.put("ok", true);
        res.put("msg", "预约成功，排队序号：" + reservation.getQueueNo());
        res.put("queueNo", reservation.getQueueNo());
        return res;
    }

    /**
     * 读者取消自己的预约。
     */
    public boolean cancelByReader(long resvId, long readerId) {
        BookReservation r = reservationDao.getById(resvId);
        if (r == null || !r.getReaderId().equals(readerId)) {
            return false;
        }
        return reservationDao.cancel(resvId) > 0;
    }

    /**
     * 馆员确认取书：将"已锁定"的预约置为已完成。
     */
    public boolean confirmPickup(long resvId) {
        BookReservation r = reservationDao.getById(resvId);
        if (r == null || !"已锁定".equals(r.getStatus())) {
            return false;
        }
        Map<String, Object> p = new HashMap<>();
        p.put("resvId", resvId);
        p.put("status", "已完成");
        p.put("finishDate", new Date());
        p.put("lockExpire", null);
        return reservationDao.updateStatus(p) > 0;
    }

    /**
     * 馆员手动取消预约。
     */
    public boolean cancelByLibrarian(long resvId) {
        return reservationDao.cancel(resvId) > 0;
    }

    /**
     * 图书归还时，将该书的第一条"排队中"记录变更为"已锁定"，并设置 48h 到期。
     * 由借还流程或馆员操作触发。
     */
    @Transactional
    public BookReservation lockFirstWhenReturn(long bookId) {
        BookReservation first = reservationDao.firstInQueue(bookId);
        if (first == null) {
            return null;
        }
        Date expire = new Date(System.currentTimeMillis() + 48L * 60 * 60 * 1000);
        Map<String, Object> p = new HashMap<>();
        p.put("resvId", first.getResvId());
        p.put("status", "已锁定");
        p.put("lockExpire", expire);
        p.put("finishDate", null);
        reservationDao.updateStatus(p);
        return first;
    }

    /**
     * 清理过期锁定记录（>48h 未取书）。
     */
    public int cleanExpired() {
        return reservationDao.expireOverdueReservations();
    }

    public List<BookReservation> listByReader(long readerId) {
        return reservationDao.listByReader(readerId);
    }

    public List<BookReservation> listAll() {
        return reservationDao.listAll();
    }

    public List<BookReservation> listByStatus(String status) {
        return reservationDao.listByStatus(status);
    }

    public BookReservation getById(long resvId) {
        return reservationDao.getById(resvId);
    }

    public Map<String, Object> stats() {
        return reservationDao.reservationStats();
    }
}
