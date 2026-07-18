package com.library.service;

import com.library.bean.Message;
import com.library.bean.Notification;
import com.library.dao.MessageDao;
import com.library.dao.NotificationDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class NotificationService {
    public static final String TYPE_DUE_SOON = "DUE_SOON";
    public static final String TYPE_OVERDUE = "OVERDUE_REMIND";

    @Autowired
    private NotificationDao notificationDao;
    @Autowired
    private MessageDao messageDao;

    public Map<String, Object> generateBorrowReminders(int dueDays) {
        int safeDays = dueDays <= 0 ? 3 : dueDays;
        int dueCreated = generate(notificationDao.listDueCandidates(safeDays), TYPE_DUE_SOON);
        int overdueCreated = generate(notificationDao.listOverdueCandidates(), TYPE_OVERDUE);
        Map<String, Object> result = new HashMap<>();
        result.put("dueCreated", dueCreated);
        result.put("overdueCreated", overdueCreated);
        result.put("totalCreated", dueCreated + overdueCreated);
        result.put("dueDays", safeDays);
        return result;
    }

    public Map<String, Object> summary() {
        return notificationDao.summary();
    }

    public List<Notification> listRecent(int limit) {
        return notificationDao.listRecent(limit <= 0 ? 20 : limit);
    }

    private int generate(List<Map<String, Object>> candidates, String type) {
        int created = 0;
        for (Map<String, Object> row : candidates) {
            Long serNum = asLong(first(row, "serNum", "sernum", "ser_num"));
            if (serNum == null) {
                continue;
            }
            String uniqueKey = type + ":" + serNum;
            if (notificationDao.countByUniqueKey(uniqueKey) > 0) {
                continue;
            }
            Notification n = buildNotification(row, type, uniqueKey);
            if (notificationDao.add(n) > 0) {
                Message m = new Message();
                m.setReaderId(n.getReaderId());
                m.setTitle(n.getTitle());
                m.setContent(n.getContent());
                m.setMsgType(type);
                messageDao.addMessage(m);
                if (n.getNotificationId() != null) {
                    notificationDao.markSent(n.getNotificationId());
                }
                created++;
            }
        }
        return created;
    }

    private Notification buildNotification(Map<String, Object> row, String type, String uniqueKey) {
        String bookName = stringValue(first(row, "bookName", "bookname", "book_name"), "所借图书");
        String dueText = stringValue(first(row, "dueDate", "duedate", "due_date"), "");
        Notification n = new Notification();
        n.setReaderId(asLong(first(row, "readerId", "readerid", "reader_id")));
        n.setSerNum(asLong(first(row, "serNum", "sernum", "ser_num")));
        n.setBookId(asLong(first(row, "bookId", "bookid", "book_id")));
        n.setNoticeType(type);
        n.setUniqueKey(uniqueKey);
        n.setStatus("NEW");
        n.setDueDate(asDate(first(row, "dueDate", "duedate", "due_date")));
        if (TYPE_OVERDUE.equals(type)) {
            String overdueDays = stringValue(first(row, "overdueDays", "overduedays", "overdue_days"), "1");
            n.setTitle("图书逾期提醒");
            n.setContent("《" + bookName + "》已逾期 " + overdueDays + " 天，请尽快归还。应还日期：" + dueText);
        } else {
            String daysLeft = stringValue(first(row, "daysLeft", "daysleft", "days_left"), "3");
            n.setTitle("图书即将到期提醒");
            n.setContent("《" + bookName + "》还有 " + daysLeft + " 天到期，请留意归还时间。应还日期：" + dueText);
        }
        return n;
    }

    private Object first(Map<String, Object> row, String... keys) {
        if (row == null) {
            return null;
        }
        for (String key : keys) {
            if (row.containsKey(key)) {
                return row.get(key);
            }
        }
        return null;
    }

    private Long asLong(Object value) {
        if (value == null) return null;
        if (value instanceof Number) return ((Number) value).longValue();
        return Long.parseLong(String.valueOf(value));
    }

    private java.util.Date asDate(Object value) {
        if (value instanceof java.util.Date) {
            return (java.util.Date) value;
        }
        return null;
    }

    private String stringValue(Object value, String fallback) {
        return value == null ? fallback : String.valueOf(value);
    }
}
