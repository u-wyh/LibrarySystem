/**
 * 作用：用户兴趣画像数据访问层。
 */
package com.library.dao;

import com.library.bean.UserProfile;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.List;
import java.util.Map;

@Repository
public class UserProfileDao {
    private static final String NAMESPACE = "com.library.dao.UserProfileDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public int deleteAll() {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteAll");
    }

    public int deleteByReader(long readerId) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteByReader", readerId);
    }

    public int insertAllFromStats() {
        return sqlSessionTemplate.insert(NAMESPACE + "insertAllFromStats");
    }

    public int insertOneFromStats(long readerId) {
        return sqlSessionTemplate.insert(NAMESPACE + "insertOneFromStats", readerId);
    }

    public List<UserProfile> listAll() {
        return sqlSessionTemplate.selectList(NAMESPACE + "listAll");
    }

    public UserProfile getByReader(long readerId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getByReader", readerId);
    }

    public List<Map<String, Object>> categoryStats(long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "categoryStats", readerId);
    }

    public List<Map<String, Object>> authorStats(long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "authorStats", readerId);
    }
}
