/**
 * 作用：消息盒子数据访问层。
 */
package com.library.dao;

import com.library.bean.Message;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class MessageDao {

    private final static String NAMESPACE = "com.library.dao.MessageDao.";
    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public int addMessage(Message m) {
        return sqlSessionTemplate.insert(NAMESPACE + "addMessage", m);
    }

    public int addBatchMessages(List<Message> list) {
        if (list == null || list.isEmpty()) return 0;
        return sqlSessionTemplate.insert(NAMESPACE + "addBatchMessages", list);
    }

    public List<Message> listByReader(Map<String, Object> params) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listByReader", params);
    }

    public int countUnread(long readerId) {
        Integer n = sqlSessionTemplate.selectOne(NAMESPACE + "countUnread", readerId);
        return n == null ? 0 : n;
    }

    public int markRead(long msgId) {
        return sqlSessionTemplate.update(NAMESPACE + "markRead", msgId);
    }

    public int markAllRead(long readerId) {
        return sqlSessionTemplate.update(NAMESPACE + "markAllRead", readerId);
    }

    public int deleteOne(long msgId) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteOne", msgId);
    }

    public int deleteAllRead(long readerId) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteAllRead", readerId);
    }
}
