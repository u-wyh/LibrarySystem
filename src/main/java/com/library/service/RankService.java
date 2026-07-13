/**
 * 作用：热门图书榜单服务，按综合热度、借阅、收藏和评分维度查询真实业务数据。
 */
package com.library.service;

import com.library.bean.BookRank;
import com.library.dao.RankDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class RankService {
    public static final String HOT = "hot";
    public static final String BORROW = "borrow";
    public static final String FAVORITE = "favorite";
    public static final String RATING = "rating";

    @Autowired
    private RankDao rankDao;

    public List<BookRank> list(String type, int limit) {
        String normalized = normalizeType(type);
        int safeLimit = limit <= 0 ? 20 : Math.min(limit, 100);
        if (BORROW.equals(normalized)) {
            return rankDao.listBorrow(safeLimit);
        }
        if (FAVORITE.equals(normalized)) {
            return rankDao.listFavorite(safeLimit);
        }
        if (RATING.equals(normalized)) {
            return rankDao.listRating(safeLimit);
        }
        return rankDao.listHot(safeLimit);
    }

    public String normalizeType(String type) {
        if (BORROW.equals(type) || FAVORITE.equals(type) || RATING.equals(type)) {
            return type;
        }
        return HOT;
    }
}
