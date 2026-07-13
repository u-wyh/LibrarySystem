/**
 * 作用：公告管理数据访问层。
 */
package com.library.dao;

import com.library.bean.Announcement;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class AnnouncementDao {

    private static final String NAMESPACE = "com.library.dao.AnnouncementDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public List<Announcement> listAll() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listAll");
    }

    public List<Announcement> listPublished() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listPublished");
    }

    public List<Announcement> listPublishedForRole(String roleCode) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listPublishedForRole", roleCode);
    }

    public List<Announcement> listLatestPublished(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listLatestPublished", limit);
    }

    public List<Announcement> listLatestPublishedForRole(String roleCode, int limit) {
        Map<String, Object> params = new HashMap<>();
        params.put("roleCode", roleCode);
        params.put("limit", limit);
        return sqlSessionTemplate.selectList(NAMESPACE + "listLatestPublishedForRole", params);
    }

    public Announcement getById(long annId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getById", annId);
    }

    public int add(Announcement announcement) {
        return sqlSessionTemplate.insert(NAMESPACE + "add", announcement);
    }

    public int update(Announcement announcement) {
        return sqlSessionTemplate.update(NAMESPACE + "update", announcement);
    }

    public int delete(long annId) {
        return sqlSessionTemplate.delete(NAMESPACE + "delete", annId);
    }

    public int updateStatus(long annId, String status) {
        Map<String, Object> params = new HashMap<>();
        params.put("annId", annId);
        params.put("status", status);
        return sqlSessionTemplate.update(NAMESPACE + "updateStatus", params);
    }
}
