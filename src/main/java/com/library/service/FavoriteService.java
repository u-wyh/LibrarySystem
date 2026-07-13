/**
 * 作用：图书收藏业务服务，保证同一读者不会重复收藏同一本书。
 */
package com.library.service;

import com.library.bean.Favorite;
import com.library.dao.FavoriteDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class FavoriteService {
    @Autowired
    private FavoriteDao favoriteDao;

    @Autowired
    private BehaviorService behaviorService;

    public boolean isFavorite(long readerId, long bookId) {
        return favoriteDao.exists(readerId, bookId);
    }

    public boolean setFavorite(long readerId, long bookId, boolean favorite) {
        boolean current = favoriteDao.exists(readerId, bookId);
        if (favorite == current) {
            return current;
        }
        if (favorite) {
            if (favoriteDao.add(readerId, bookId) > 0) {
                behaviorService.record(readerId, bookId, BehaviorService.FAVORITE, null);
                return true;
            }
            return false;
        }
        if (favoriteDao.delete(readerId, bookId) > 0) {
            behaviorService.record(readerId, bookId, BehaviorService.UNFAVORITE, null);
        }
        return false;
    }

    public boolean toggle(long readerId, long bookId) {
        return setFavorite(readerId, bookId, !favoriteDao.exists(readerId, bookId));
    }

    public List<Favorite> listByReader(long readerId) {
        return favoriteDao.listByReader(readerId);
    }

    public Map<Long, Boolean> favoriteBookMap(long readerId) {
        Map<Long, Boolean> result = new HashMap<>();
        for (Long bookId : favoriteDao.listBookIdsByReader(readerId)) {
            result.put(bookId, true);
        }
        return result;
    }
}
