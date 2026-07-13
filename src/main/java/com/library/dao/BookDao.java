/**
 * 作用：图书 DAO 接口，声明图书增删改查、库存变更和条件检索操作。
 */
package com.library.dao;

import com.library.bean.Book;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class BookDao {

    private final static String NAMESPACE = "com.library.dao.BookDao.";
    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    /**
     * 按关键词统计匹配图书数量。
     */
    public int matchBook(final String searchWord) {
        String search = "%" + searchWord + "%";
        return sqlSessionTemplate.selectOne(NAMESPACE + "matchBook", search);
    }

    /**
     * 按关键词查询图书列表。
     */
    public ArrayList<Book> queryBook(final String searchWord) {
        String search = "%" + searchWord + "%";
        List<Book> result = sqlSessionTemplate.selectList(NAMESPACE + "queryBook", search);
        return (ArrayList<Book>) result;
    }

    /**
     * 按分类、作者和书名组合条件查询图书列表。
     */
    public ArrayList<Book> queryBooksByConditions(final Integer classId, final String author, final String name) {
        Map<String, Object> params = new HashMap<>();
        params.put("classId", classId);
        params.put("author", wrapLike(author));
        params.put("name", wrapLike(name));
        List<Book> result = sqlSessionTemplate.selectList(NAMESPACE + "queryBooksByConditions", params);
        return (ArrayList<Book>) result;
    }

    /**
     * 查询全部图书列表。
     */
    public ArrayList<Book> getAllBooks() {
        List<Book> result = sqlSessionTemplate.selectList(NAMESPACE + "getAllBooks");
        return (ArrayList<Book>) result;
    }

    /**
     * 查询首页展示的推荐图书。
     */
    public ArrayList<Book> getRecommendedBooks(int limit) {
        List<Book> result = sqlSessionTemplate.selectList(NAMESPACE + "getRecommendedBooks", limit);
        return (ArrayList<Book>) result;
    }

    /**
     * 插入一条图书记录。
     */
    public int addBook(final Book book) {
        return sqlSessionTemplate.insert(NAMESPACE + "addBook", book);
    }

    /**
     * 按组合条件统计匹配图书数量。
     */
    public int matchBooksByConditions(final Integer classId, final String author, final String name) {
        Map<String, Object> params = new HashMap<>();
        params.put("classId", classId);
        params.put("author", wrapLike(author));
        params.put("name", wrapLike(name));
        return sqlSessionTemplate.selectOne(NAMESPACE + "matchBooksByConditions", params);
    }

    /**
     * 根据图书编号查询图书详情。
     */
    public Book getBook(final long bookId) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getBook", bookId);
    }

    /**
     * 根据图书编号更新图书信息。
     */
    public int editBook(final Book book) {
        return sqlSessionTemplate.update(NAMESPACE + "editBook", book);
    }

    /**
     * 根据图书编号删除图书记录。
     */
    public int deleteBook(final long bookId) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteBook", bookId);
    }

    /**
     * 切换推荐标记。
     */
    public int updateRecommendFlag(long bookId, int recommendFlag) {
        Map<String, Object> params = new HashMap<>();
        params.put("bookId", bookId);
        params.put("recommendFlag", recommendFlag);
        return sqlSessionTemplate.update(NAMESPACE + "updateRecommendFlag", params);
    }

    /**
     * 把查询词包装为SQL模糊匹配字符串。
     */
    private String wrapLike(String text) {
        if (text == null) {
            return null;
        }
        String trimmed = text.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        return "%" + trimmed + "%";
    }
}
