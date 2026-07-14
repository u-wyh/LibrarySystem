/**
 * 作用：用户兴趣画像服务，基于借阅、收藏、评分评论和行为记录生成画像。
 */
package com.library.service;

import com.library.bean.UserProfile;
import com.library.dao.UserProfileDao;
import org.springframework.stereotype.Service;

import javax.annotation.Resource;
import java.util.List;
import java.util.Map;

@Service
public class UserProfileService {
    @Resource
    private UserProfileDao userProfileDao;

    public void refreshAll() {
        userProfileDao.deleteAll();
        userProfileDao.insertAllFromStats();
    }

    public void refreshOne(long readerId) {
        userProfileDao.deleteByReader(readerId);
        userProfileDao.insertOneFromStats(readerId);
    }

    public List<UserProfile> listAll() {
        return userProfileDao.listAll();
    }

    public UserProfile getOrRefresh(long readerId) {
        UserProfile profile = userProfileDao.getByReader(readerId);
        if (profile == null) {
            refreshOne(readerId);
            profile = userProfileDao.getByReader(readerId);
        }
        return profile;
    }

    public List<Map<String, Object>> categoryStats(long readerId) {
        return userProfileDao.categoryStats(readerId);
    }

    public List<Map<String, Object>> authorStats(long readerId) {
        return userProfileDao.authorStats(readerId);
    }
}
