package com.library.service;

import com.library.dao.StatisticsDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

@Service
public class StatisticsService {
    @Autowired
    private StatisticsDao statisticsDao;
    @Autowired
    private BookService bookService;
    @Autowired
    private AnnouncementService announcementService;
    @Autowired
    private RedisCacheService redisCacheService;

    public Map<String, Object> dashboard() {
        Map<String, Object> data = new HashMap<>();
        Map<String, Object> overview = statisticsDao.overview();
        long active = asLong(overview.get("activeBorrows"));
        long overdue = asLong(overview.get("overdueBorrows"));
        overview.put("overdueRate", active == 0 ? BigDecimal.ZERO :
                new BigDecimal(overdue * 100.0 / active).setScale(2, BigDecimal.ROUND_HALF_UP));
        data.put("overview", overview);
        data.put("trend", statisticsDao.borrowTrend(30));
        data.put("popularCategories", statisticsDao.popularCategories(8));
        data.put("activeReaders", statisticsDao.activeReaders(8));
        data.put("collectionStatus", statisticsDao.collectionStatus());
        return data;
    }

    public Map<String, Object> overview() {
        return statisticsDao.overview();
    }

    public Map<String, Object> runCacheBenchmark(int users, int requestsPerUser) {
        int safeUsers = Math.max(1, Math.min(users, 200));
        int safeRequests = Math.max(1, Math.min(requestsPerUser, 200));
        boolean original = redisCacheService.isEnabled();
        Map<String, Object> result = new HashMap<>();
        redisCacheService.setEnabled(false);
        long noCacheMs = runScenario(safeUsers, safeRequests);
        redisCacheService.setEnabled(true);
        long cacheMs = runScenario(safeUsers, safeRequests);
        redisCacheService.setEnabled(original);
        result.put("users", safeUsers);
        result.put("requestsPerUser", safeRequests);
        result.put("totalRequests", safeUsers * safeRequests);
        result.put("noCacheMs", noCacheMs);
        result.put("cacheMs", cacheMs);
        result.put("improvement", noCacheMs <= 0 ? "0%" :
                String.format("%.2f%%", ((noCacheMs - cacheMs) * 100.0 / noCacheMs)));
        result.put("cacheStatus", redisCacheService.status());
        return result;
    }

    private long runScenario(int users, int requestsPerUser) {
        ExecutorService pool = Executors.newFixedThreadPool(users);
        long start = System.nanoTime();
        for (int i = 0; i < users; i++) {
            pool.submit(new Runnable() {
                @Override
                public void run() {
                    for (int j = 0; j < requestsPerUser; j++) {
                        bookService.getRecommendedBooks(6);
                        bookService.getBook(1L);
                        announcementService.listLatestPublished(4);
                    }
                }
            });
        }
        pool.shutdown();
        try {
            pool.awaitTermination(5, TimeUnit.MINUTES);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        return TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - start);
    }

    private long asLong(Object value) {
        if (value == null) return 0L;
        if (value instanceof Number) return ((Number) value).longValue();
        return Long.parseLong(String.valueOf(value));
    }
}
