/**
 * 作用：热门图书榜单数据访问层。
 */
package com.library.dao;

import com.library.bean.BookRank;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.List;

@Repository
public class RankDao {
    private static final String NAMESPACE = "com.library.dao.InteractionMapper.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public List<BookRank> listHot(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listHotRank", limit);
    }

    public List<BookRank> listBorrow(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listBorrowRank", limit);
    }

    public List<BookRank> listFavorite(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listFavoriteRank", limit);
    }

    public List<BookRank> listRating(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listRatingRank", limit);
    }
}
