/**
 * 作用：图书向量实体，存储图书的 Embedding 向量，用于语义搜索和推荐。
 */
package com.library.bean;

import java.io.Serializable;
import java.util.Date;

public class BookEmbedding implements Serializable {

    private long bookId;
    private float[] embedding;
    private Date updatedAt;

    public long getBookId() {
        return bookId;
    }

    public void setBookId(long bookId) {
        this.bookId = bookId;
    }

    public float[] getEmbedding() {
        return embedding;
    }

    public void setEmbedding(float[] embedding) {
        this.embedding = embedding;
    }

    public Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Date updatedAt) {
        this.updatedAt = updatedAt;
    }
}
