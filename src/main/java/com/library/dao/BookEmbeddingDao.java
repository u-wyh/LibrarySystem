/**
 * 作用：图书向量 DAO，负责 book_embedding 表的增删改查。
 */
package com.library.dao;

import com.library.bean.BookEmbedding;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class BookEmbeddingDao {

    private static final String NAMESPACE = "com.library.dao.BookEmbeddingDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    /**
     * 获取所有图书的向量。
     */
    public List<BookEmbedding> getAll() {
        return sqlSessionTemplate.selectList(NAMESPACE + "getAll");
    }

    /**
     * 根据图书 ID 获取向量。
     */
    public BookEmbedding getByBookId(long bookId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getByBookId", bookId);
    }

    /**
     * 插入或更新向量（向量以 JSON 字符串形式存储）。
     */
    public int saveOrUpdate(long bookId, String embeddingJson) {
        Map<String, Object> params = new HashMap<>();
        params.put("bookId", bookId);
        params.put("embedding", embeddingJson);
        return sqlSessionTemplate.insert(NAMESPACE + "saveOrUpdate", params);
    }

    /**
     * 删除指定图书的向量。
     */
    public int delete(long bookId) {
        return sqlSessionTemplate.delete(NAMESPACE + "delete", bookId);
    }

    /**
     * 统计已有向量的图书数量。
     */
    public int count() {
        Integer count = sqlSessionTemplate.selectOne(NAMESPACE + "count");
        return count == null ? 0 : count;
    }
}
