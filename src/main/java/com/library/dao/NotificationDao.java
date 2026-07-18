package com.library.dao;

import com.library.bean.Notification;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class NotificationDao {
    private static final String NAMESPACE = "com.library.dao.NotificationDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public List<Map<String, Object>> listDueCandidates(int dueDays) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listDueCandidates", dueDays);
    }

    public List<Map<String, Object>> listOverdueCandidates() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listOverdueCandidates");
    }

    public int countByUniqueKey(String uniqueKey) {
        Integer n = sqlSessionTemplate.selectOne(NAMESPACE + "countByUniqueKey", uniqueKey);
        return n == null ? 0 : n;
    }

    public int add(Notification notification) {
        return sqlSessionTemplate.insert(NAMESPACE + "add", notification);
    }

    public int markSent(long notificationId) {
        return sqlSessionTemplate.update(NAMESPACE + "markSent", notificationId);
    }

    public List<Notification> listRecent(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listRecent", limit);
    }

    public Map<String, Object> summary() {
        Map<String, Object> result = sqlSessionTemplate.selectOne(NAMESPACE + "summary");
        return result == null ? new HashMap<String, Object>() : result;
    }
}
