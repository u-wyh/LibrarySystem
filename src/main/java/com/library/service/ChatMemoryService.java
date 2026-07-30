/**
 * 作用：AI 对话短期记忆管理，按 readerId 存储每名读者的对话上下文。
 *      纯内存实现（ConcurrentHashMap），不依赖 Redis 或数据库。
 *      用于解决跨轮引用问题，如："我想看宋江那本书" → "帮我借这本书"
 */
package com.library.service;

import org.springframework.stereotype.Service;

import javax.annotation.PostConstruct;
import javax.annotation.PreDestroy;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

@Service
public class ChatMemoryService {

    /** 每条记忆的 TTL（毫秒） */
    private static final long TTL_MS = 30 * 60 * 1000L; // 30 分钟

    /** 一个 reader 最多保留几条消息（用户 + 助手各算一条） */
    private static final int MAX_MESSAGES = 10;

    /** 存储：readerId → 记忆条目 */
    private final ConcurrentHashMap<Long, ChatMemoryEntry> store = new ConcurrentHashMap<>();

    /** 定期清理过期条目的定时器 */
    private ScheduledExecutorService cleaner;

    private final AtomicInteger totalEntries = new AtomicInteger(0);

    @PostConstruct
    public void init() {
        cleaner = Executors.newSingleThreadScheduledExecutor(r -> {
            Thread t = new Thread(r, "chat-memory-cleaner");
            t.setDaemon(true);
            return t;
        });
        // 每 5 分钟清理一次过期条目
        cleaner.scheduleAtFixedRate(this::prune, 5, 5, TimeUnit.MINUTES);
    }

    @PreDestroy
    public void destroy() {
        if (cleaner != null) {
            cleaner.shutdownNow();
        }
    }

    // ============================================================
    // 对外方法
    // ============================================================

    /**
     * 获取指定读者最近 N 条消息，用于传给 LLM 作为对话历史。
     * 返回 List<Map>，每条有 "role" 和 "content" 字段。
     */
    public List<Map<String, Object>> getHistory(long readerId, int maxMessages) {
        ChatMemoryEntry entry = store.get(readerId);
        if (entry == null) return Collections.emptyList();

        entry.lastAccessTime = System.currentTimeMillis();

        List<Map<String, Object>> result = new ArrayList<>();
        // 从最旧到最新取 maxMessages 条
        synchronized (entry.messages) {
            int from = Math.max(0, entry.messages.size() - maxMessages);
            for (int i = from; i < entry.messages.size(); i++) {
                Message msg = entry.messages.get(i);
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("role", msg.role);
                m.put("content", msg.content);
                result.add(m);
            }
        }
        return result;
    }

    /**
     * 追加一条消息到读者的对话记录中。
     */
    public void addMessage(long readerId, String role, String content) {
        if (content == null || content.isEmpty()) return;

        ChatMemoryEntry entry = getOrCreate(readerId);
        entry.lastAccessTime = System.currentTimeMillis();

        synchronized (entry.messages) {
            entry.messages.add(new Message(role, content));
            while (entry.messages.size() > MAX_MESSAGES) {
                entry.messages.removeFirst();
            }
        }
    }

    /**
     * 记录读者最近提到的图书。
     */
    public void setLastBook(long readerId, String bookName, Long bookId) {
        ChatMemoryEntry entry = getOrCreate(readerId);
        entry.lastAccessTime = System.currentTimeMillis();
        entry.lastBookName = bookName;
        entry.lastBookId = bookId;
    }

    /**
     * 获取最近提到的书名，如果没有则返回 null。
     */
    public String getLastBookName(long readerId) {
        ChatMemoryEntry entry = store.get(readerId);
        if (entry == null) return null;
        if (expired(entry)) {
            store.remove(readerId);
            totalEntries.decrementAndGet();
            return null;
        }
        entry.lastAccessTime = System.currentTimeMillis();
        return entry.lastBookName;
    }

    /**
     * 获取最近提到的图书 ID，如果没有则返回 null。
     */
    public Long getLastBookId(long readerId) {
        ChatMemoryEntry entry = store.get(readerId);
        if (entry == null) return null;
        if (expired(entry)) {
            store.remove(readerId);
            totalEntries.decrementAndGet();
            return null;
        }
        entry.lastAccessTime = System.currentTimeMillis();
        return entry.lastBookId;
    }

    /**
     * 清除最近提到的图书引用（借/还成功后调用防止陈旧引用）。
     */
    public void invalidateLastBook(long readerId) {
        ChatMemoryEntry entry = store.get(readerId);
        if (entry != null) {
            entry.lastBookName = null;
            entry.lastBookId = null;
        }
    }

    /**
     * 清空读者记忆。
     */
    public void clear(long readerId) {
        ChatMemoryEntry removed = store.remove(readerId);
        if (removed != null) {
            totalEntries.decrementAndGet();
        }
    }

    /**
     * 获取当前记忆条目数（用于监控/调试）。
     */
    public int size() {
        return totalEntries.get();
    }

    // ============================================================
    // 内部方法
    // ============================================================

    private ChatMemoryEntry getOrCreate(long readerId) {
        ChatMemoryEntry existing = store.get(readerId);
        if (existing != null) {
            if (expired(existing)) {
                store.remove(readerId);
                totalEntries.decrementAndGet();
            } else {
                return existing;
            }
        }
        ChatMemoryEntry fresh = new ChatMemoryEntry();
        ChatMemoryEntry old = store.putIfAbsent(readerId, fresh);
        if (old == null) {
            totalEntries.incrementAndGet();
            return fresh;
        }
        return old;
    }

    private boolean expired(ChatMemoryEntry entry) {
        return (System.currentTimeMillis() - entry.lastAccessTime) > TTL_MS;
    }

    /** 遍历清理过期条目 */
    private void prune() {
        int removed = 0;
        for (Map.Entry<Long, ChatMemoryEntry> e : store.entrySet()) {
            if (expired(e.getValue())) {
                store.remove(e.getKey());
                removed++;
            }
        }
        if (removed > 0) {
            totalEntries.addAndGet(-removed);
        }
    }

    // ============================================================
    // 内部数据结构
    // ============================================================

    private static class ChatMemoryEntry {
        /** 最近提到的书名 */
        String lastBookName;
        /** 最近提到的图书 ID */
        Long lastBookId;
        /** 对话消息列表（从头到尾） */
        final LinkedList<Message> messages = new LinkedList<>();
        /** 最后访问时间，用于 TTL 判断 */
        long lastAccessTime = System.currentTimeMillis();
    }

    private static class Message {
        final String role;    // "user" / "assistant"
        final String content; // 文本内容

        Message(String role, String content) {
            this.role = role;
            this.content = content;
        }
    }
}
