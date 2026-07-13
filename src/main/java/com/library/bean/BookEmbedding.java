/**
 * 作用：图书向量实体，存储图书的 Embedding 向量，用于语义搜索和推荐。
 *      向量以 JSON 字符串形式存储在数据库（TEXT 类型），
 *      Java 侧通过 helper 方法在 float[] 和 String 之间转换。
 */
package com.library.bean;

import java.io.Serializable;
import java.util.Date;

public class BookEmbedding implements Serializable {

    private long bookId;
    /** 数据库存储的原始向量字符串（JSON float 数组） */
    private String embedding;
    private Date updatedAt;

    public long getBookId() {
        return bookId;
    }

    public void setBookId(long bookId) {
        this.bookId = bookId;
    }

    /**
     * 获取数据库原样的向量字符串。
     */
    public String getEmbedding() {
        return embedding;
    }

    /**
     * 设置数据库原样的向量字符串。
     */
    public void setEmbedding(String embedding) {
        this.embedding = embedding;
    }

    public Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Date updatedAt) {
        this.updatedAt = updatedAt;
    }
}
