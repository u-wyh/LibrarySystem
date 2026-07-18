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
    @Autowired
    private RedisCacheService redisCacheService;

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
        return redisCacheService.getOrLoad("book:all", new java.util.concurrent.Callable<ArrayList<Book>>() {
            @Override
            public ArrayList<Book> call() {
                return bookDao.getAllBooks();
            }
        });
    }

    /**
     * 获取读者首页展示的推荐图书。
     */
    public ArrayList<Book> getRecommendedBooks(int limit) {
        final int safeLimit = limit <= 0 ? 6 : limit;
        return redisCacheService.getOrLoad("home:recommended:" + safeLimit, new java.util.concurrent.Callable<ArrayList<Book>>() {
            @Override
            public ArrayList<Book> call() {
                return bookDao.getRecommendedBooks(safeLimit);
            }
        });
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
        boolean ok = bookDao.addBook(book) > 0;
        if (ok) {
            invalidateBookCache(null);
        }
        return ok;
    }

    /**
     * 根据图书编号获取图书详情。
     */
    public Book getBook(Long bookId) {
        if (bookId == null) {
            return null;
        }
        final Long id = bookId;
        return redisCacheService.getOrLoad("book:detail:" + id, new java.util.concurrent.Callable<Book>() {
            @Override
            public Book call() {
                return bookDao.getBook(id);
            }
        });
    }

    /**
     * 更新图书信息。
     */
    public boolean editBook(Book book) {
        boolean ok = bookDao.editBook(book) > 0;
        if (ok) {
            invalidateBookCache(book == null ? null : book.getBookId());
        }
        return ok;
    }

    /**
     * 根据图书编号删除图书。
     */
    public boolean deleteBook(Long bookId) {
        boolean ok = bookDao.deleteBook(bookId) > 0;
        if (ok) {
            invalidateBookCache(bookId);
        }
        return ok;
    }

    /**
     * 设置或取消推荐标记。
     */
    public boolean updateRecommendFlag(Long bookId, boolean enabled) {
        boolean ok = bookDao.updateRecommendFlag(bookId, enabled ? 1 : 0) > 0;
        if (ok) {
            invalidateBookCache(bookId);
        }
        return ok;
    }

    public void invalidateBookCache(Long bookId) {
        redisCacheService.invalidate("book:all");
        redisCacheService.invalidatePrefix("home:");
        if (bookId == null) {
            redisCacheService.invalidatePrefix("book:detail:");
        } else {
            redisCacheService.invalidate("book:detail:" + bookId);
        }
    }
}
