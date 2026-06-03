/**
 * 作用：消息盒子服务层。
 */
package com.library.service;

import com.library.bean.Message;
import com.library.dao.MessageDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class MessageService {

    @Autowired
    private MessageDao messageDao;

    public List<Message> listByReader(long readerId, String msgType) {
        Map<String, Object> p = new HashMap<>();
        p.put("readerId", readerId);
        p.put("msgType", (msgType == null || msgType.isEmpty()) ? "all" : msgType);
        return messageDao.listByReader(p);
    }

    public int unreadCount(long readerId) {
        return messageDao.countUnread(readerId);
    }

    public boolean markRead(long msgId) {
        return messageDao.markRead(msgId) > 0;
    }

    public int markAllRead(long readerId) {
        return messageDao.markAllRead(readerId);
    }

    public boolean deleteOne(long msgId) {
        return messageDao.deleteOne(msgId) > 0;
    }

    public int deleteAllRead(long readerId) {
        return messageDao.deleteAllRead(readerId);
    }

    public boolean send(long readerId, String title, String content, String msgType) {
        Message m = new Message();
        m.setReaderId(readerId);
        m.setTitle(title);
        m.setContent(content);
        m.setMsgType(msgType);
        return messageDao.addMessage(m) > 0;
    }
}
