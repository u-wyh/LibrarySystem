/**
 * 作用：图书业务服务层，封装图书管理规则并协调控制层与数据层。
 */
package com.library.service;

import com.library.bean.Book;
import com.library.dao.BookDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;

@Service
public class BookService {
    @Autowired
    private BookDao bookDao;

    /**
     * 按关键字查询图书列表。
     */
    public ArrayList<Book> queryBook(String searchWord) {
        return bookDao.queryBook(searchWord);
    }

    /**
     * 按分类、作者和书名组合条件查询图书。
     */
    public ArrayList<Book> queryBooksByConditions(Integer classId, String author, String name) {
        return bookDao.queryBooksByConditions(classId, author, name);
    }

    /**
     * 获取全部图书列表。
     */
    public ArrayList<Book> getAllBooks() {
        return bookDao.getAllBooks();
    }

    /**
     * 获取读者首页展示的推荐图书。
     */
    public ArrayList<Book> getRecommendedBooks(int limit) {
        return bookDao.getRecommendedBooks(limit <= 0 ? 6 : limit);
    }

    /**
     * 判断是否存在匹配关键字的图书。
     */
    public boolean matchBook(String searchWord) {
        return bookDao.matchBook(searchWord) > 0;
    }

    /**
     * 判断是否存在满足组合条件的图书。
     */
    public boolean matchBooksByConditions(Integer classId, String author, String name) {
        return bookDao.matchBooksByConditions(classId, author, name) > 0;
    }

    /**
     * 新增图书记录。
     */
    public boolean addBook(Book book) {
        return bookDao.addBook(book) > 0;
    }

    /**
     * 根据图书编号获取图书详情。
     */
    public Book getBook(Long bookId) {
        return bookDao.getBook(bookId);
    }

    /**
     * 更新图书信息。
     */
    public boolean editBook(Book book) {
        return bookDao.editBook(book) > 0;
    }

    /**
     * 根据图书编号删除图书。
     */
    public boolean deleteBook(Long bookId) {
        return bookDao.deleteBook(bookId) > 0;
    }

    /**
     * 设置或取消推荐标记。
     */
    public boolean updateRecommendFlag(Long bookId, boolean enabled) {
        return bookDao.updateRecommendFlag(bookId, enabled ? 1 : 0) > 0;
    }

}
