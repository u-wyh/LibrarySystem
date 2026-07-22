package com.library.service;

import com.library.dao.StatisticsDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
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
        int safeUsers = Math.max(1, Math.min(users, 500));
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

    public Map<String, Object> runCacheBenchmarkSuite(int requestsPerUser) {
        int[] userGroups = {10, 50, 100, 200, 500};
        List<Map<String, Object>> rows = new ArrayList<>();
        for (int users : userGroups) {
            Map<String, Object> row = runCacheBenchmark(users, requestsPerUser);
            long noCacheMs = asLong(row.get("noCacheMs"));
            long cacheMs = asLong(row.get("cacheMs"));
            long totalRequests = asLong(row.get("totalRequests"));
            row.put("noCacheAvgMs", avgMs(noCacheMs, totalRequests));
            row.put("cacheAvgMs", avgMs(cacheMs, totalRequests));
            row.put("noCacheThroughput", throughput(totalRequests, noCacheMs));
            row.put("cacheThroughput", throughput(totalRequests, cacheMs));
            rows.add(row);
        }
        Map<String, Object> result = new HashMap<>();
        result.put("requestsPerUser", Math.max(1, Math.min(requestsPerUser, 200)));
        result.put("rows", rows);
        result.put("cacheStatus", redisCacheService.status());
        return result;
    }

    private long runScenario(int users, int requestsPerUser) {
        ExecutorService pool = Executors.newFixedThreadPool(Math.min(users, 100));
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

    private double avgMs(long totalMs, long totalRequests) {
        if (totalRequests <= 0) return 0.0;
        return Math.round((totalMs * 1.0 / totalRequests) * 100.0) / 100.0;
    }

    private double throughput(long totalRequests, long totalMs) {
        if (totalMs <= 0) return totalRequests;
        return Math.round((totalRequests * 1000.0 / totalMs) * 100.0) / 100.0;
    }

    private long asLong(Object value) {
        if (value == null) return 0L;
        if (value instanceof Number) return ((Number) value).longValue();
        return Long.parseLong(String.valueOf(value));
    }
}
