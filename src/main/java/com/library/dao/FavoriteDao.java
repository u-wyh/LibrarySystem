/**
 * 作用：图书收藏数据访问层。
 */
package com.library.dao;

import com.library.bean.Favorite;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class FavoriteDao {
    private static final String NAMESPACE = "com.library.dao.InteractionMapper.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public boolean exists(long readerId, long bookId) {
        Integer count = sqlSessionTemplate.selectOne(NAMESPACE + "favoriteExists", params(readerId, bookId));
        return count != null && count > 0;
    }

    public int add(long readerId, long bookId) {
        return sqlSessionTemplate.insert(NAMESPACE + "addFavorite", params(readerId, bookId));
    }

    public int delete(long readerId, long bookId) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteFavorite", params(readerId, bookId));
    }

    public List<Favorite> listByReader(long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listFavoritesByReader", readerId);
    }

    public List<Long> listBookIdsByReader(long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listFavoriteBookIds", readerId);
    }

    private Map<String, Object> params(long readerId, long bookId) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        params.put("bookId", bookId);
        return params;
    }
}
