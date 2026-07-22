/**
 * 作用：向量服务。负责批量生成图书 Embedding、向量检索与相似度排序。
 */
package com.library.service;

import com.library.bean.Book;
import com.library.bean.BookEmbedding;
import com.library.dao.BookDao;
import com.library.dao.BookEmbeddingDao;
import com.library.util.EmbeddingUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
public class EmbeddingService {

    @Autowired
    private EmbeddingUtil embeddingUtil;

    @Autowired
    private BookEmbeddingDao bookEmbeddingDao;

    @Autowired
    private BookDao bookDao;

    /**
     * 是否为初始化状态（向量表是否为空）。
     */
    public boolean isInitialized() {
        try {
            return bookEmbeddingDao.count() > 0;
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * 为所有图书生成 Embedding 向量（启动时初始化用）。
     * 已存在的向量会跳过。
     *
     * @return 成功生成的向量数量
     */
    public int initAllEmbeddings() {
        if (!embeddingUtil.isConfigured()) {
            System.out.println("[EmbeddingService] Embedding API 未配置，跳过初始化");
            return 0;
        }

        List<Book> allBooks = bookDao.getAllBooks();
        int success = 0;

        for (Book book : allBooks) {
            // 跳过已有向量的书
            try {
                if (bookEmbeddingDao.getByBookId(book.getBookId()) != null) {
                    continue;
                }
            } catch (Exception e) {
                System.err.println("[EmbeddingService] 向量表不可用，跳过初始化: " + e.getMessage());
                return success;
            }

            String text = buildEmbeddingText(book);
            float[] vector = embeddingUtil.getEmbedding(text);

            if (vector != null) {
                String json = embeddingUtil.vectorToJson(vector);
                bookEmbeddingDao.saveOrUpdate(book.getBookId(), json);
                success++;
            }

            // 限速，避免 API 限流
            try {
                Thread.sleep(200);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                break;
            }
        }

        System.out.println("[EmbeddingService] 向量初始化完成: " + success + " 本");
        return success;
    }

    /**
     * 为单本图书生成向量。
     */
    public boolean generateEmbedding(long bookId) {
        if (!embeddingUtil.isConfigured()) {
            return false;
        }

        Book book = bookDao.getBook(bookId);
        if (book == null) return false;

        String text = buildEmbeddingText(book);
        float[] vector = embeddingUtil.getEmbedding(text);
        if (vector != null) {
            try {
                bookEmbeddingDao.saveOrUpdate(bookId, embeddingUtil.vectorToJson(vector));
                return true;
            } catch (Exception e) {
                System.err.println("[EmbeddingService] 保存向量失败: " + e.getMessage());
                return false;
            }
        }
        return false;
    }

    /**
     * 基于向量的语义搜索。
     *
     * @param query 用户输入的搜索词
     * @param limit 返回数量
     * @return 按相似度排序的图书列表（含相似度分数）
     */
    public List<Map<String, Object>> searchByVector(String query, int limit) {
        if (!embeddingUtil.isConfigured()) {
            return new ArrayList<>();
        }

        // 1. 用户输入转向量
        float[] queryVector = embeddingUtil.getEmbedding(query);
        if (queryVector == null) {
            return new ArrayList<>();
        }

        return searchByVector(queryVector, limit);
    }

    /**
     * 直接使用向量进行搜索（用于个性化推荐：用用户偏好向量找相似图书）。
     *
     * @param queryVector 查询向量（如用户偏好向量）
     * @param limit      返回数量
     * @return 按相似度排序的图书列表
     */
    public List<Map<String, Object>> searchByVector(float[] queryVector, int limit) {

        List<BookEmbedding> allEmbeddings;
        try {
            allEmbeddings = bookEmbeddingDao.getAll();
        } catch (Exception e) {
            System.err.println("[EmbeddingService] 向量表不可用，降级为关键词搜索: " + e.getMessage());
            return new ArrayList<>();
        }
        if (allEmbeddings == null || allEmbeddings.isEmpty()) {
            return new ArrayList<>();
        }

        // 3. 计算余弦相似度
        List<ScoredBook> scored = new ArrayList<>();
        for (BookEmbedding be : allEmbeddings) {
            float[] bookVector = embeddingUtil.jsonToVector(be.getEmbedding());
            if (bookVector == null) continue;
            double similarity = embeddingUtil.cosineSimilarity(queryVector, bookVector);
            if (similarity > 0) {
                Book book = bookDao.getBook(be.getBookId());
                if (book != null) {
                    scored.add(new ScoredBook(book, similarity));
                }
            }
        }

        // 4. 按相似度排序取 Top N
        scored.sort((a, b) -> Double.compare(b.score, a.score));
        if (scored.size() > limit) {
            scored = scored.subList(0, limit);
        }

        // 5. 组装结果
        List<Map<String, Object>> result = new ArrayList<>();
        for (ScoredBook sb : scored) {
            Map<String, Object> item = new HashMap<>();
            item.put("bookId", sb.book.getBookId());
            item.put("name", sb.book.getName());
            item.put("author", sb.book.getAuthor());
            item.put("publish", sb.book.getPublish());
            item.put("className", sb.book.getClassName());
            item.put("score", Math.round(sb.score * 10000) / 10000.0);
            result.add(item);
        }

        return result;
    }

    /**
     * 拼接用于 Embedding 的文本：书名 + 简介 + 作者 + 分类。
     */
    private String buildEmbeddingText(Book book) {
        StringBuilder sb = new StringBuilder();
        sb.append(book.getName() != null ? book.getName() : "");
        sb.append(" | ");
        sb.append(book.getIntroduction() != null ? book.getIntroduction() : "");
        sb.append(" | ");
        sb.append(book.getAuthor() != null ? book.getAuthor() : "");
        sb.append(" | ");
        sb.append(book.getClassName() != null ? book.getClassName() : "");
        return sb.toString();
    }

    /**
     * 带分数的图书包装。
     */
    private static class ScoredBook {
        final Book book;
        final double score;

        ScoredBook(Book book, double score) {
            this.book = book;
            this.score = score;
        }
    }
}
