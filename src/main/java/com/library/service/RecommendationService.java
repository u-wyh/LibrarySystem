/**
 * 作用：个性化图书推荐引擎。
 *      结合三类策略为读者生成个性化推荐：
 *        1. 分类偏好（基于读者行为+借阅记录分析最喜欢的图书分类）
 *        2. 向量相似度（基于图书 Embedding 找内容相似的图书）
 *        3. 协同过滤（同分类、同作者的图书推荐）
 *      附带具体推荐理由（如"你借过文学类图书"、"同作者推荐"等）。
 */
package com.library.service;

import com.library.bean.Book;
import com.library.bean.Favorite;
import com.library.bean.Lend;
import com.library.dao.*;
import com.library.util.EmbeddingUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
public class RecommendationService {

    @Autowired
    private BookDao bookDao;
    @Autowired
    private LendDao lendDao;
    @Autowired
    private FavoriteDao favoriteDao;
    @Autowired
    private BehaviorDao behaviorDao;
    @Autowired
    private BookEmbeddingDao bookEmbeddingDao;
    @Autowired
    private EmbeddingService embeddingService;
    @Autowired
    private EmbeddingUtil embeddingUtil;

    private static final double CATEGORY_WEIGHT = 0.35;
    private static final double VECTOR_WEIGHT = 0.40;
    private static final double COLLAB_WEIGHT = 0.25;

    // class_id -> class_name 映射（从数据库读取并缓存）
    private Map<Integer, String> classNames = null;

    private Map<Integer, String> getClassNames() {
        if (classNames == null) {
            classNames = new HashMap<>();
            for (Book b : bookDao.getAllBooks()) {
                if (b.getClassName() != null && !b.getClassName().isEmpty()) {
                    classNames.put(b.getClassId(), b.getClassName());
                }
            }
        }
        return classNames;
    }

    // ================================================================
    //  对外接口
    // ================================================================

    public List<Map<String, Object>> getPersonalized(long readerId, int limit) {
        Set<Long> excludeIds = getInteractedBookIds(readerId);

        List<ScoredBook> catRecs = recommendByCategory(readerId, excludeIds, limit);
        List<ScoredBook> vecRecs = recommendByVector(readerId, excludeIds, limit);
        List<ScoredBook> collabRecs = recommendByCollaborative(readerId, excludeIds, limit);

        if (catRecs.isEmpty() && vecRecs.isEmpty() && collabRecs.isEmpty()) {
            return getHotRecommendations(limit);
        }

        return mergeAndRank(catRecs, vecRecs, collabRecs, limit);
    }

    public List<Map<String, Object>> getHotRecommendations(int limit) {
        List<Map<String, Object>> result = new ArrayList<>();
        List<Book> allBooks = bookDao.getAllBooks();
        // 按推荐标记排序，然后按bookId排序
        allBooks.sort((a, b) -> {
            int cmp = Integer.compare(b.getRecommendFlag(), a.getRecommendFlag());
            if (cmp != 0) return cmp;
            return Long.compare(a.getBookId(), b.getBookId());
        });
        for (int i = 0; i < Math.min(limit, allBooks.size()); i++) {
            Book book = allBooks.get(i);
            Map<String, Object> item = bookToMap(book);
            item.put("reason", "🔥 热门推荐");
            item.put("score", 0.5);
            result.add(item);
        }
        return result;
    }

    // ================================================================
    //  策略一：基于借阅/收藏/行为分类（45%）
    // ================================================================

    private List<ScoredBook> recommendByCategory(long readerId, Set<Long> excludeIds, int limit) {
        Map<Integer, Double> categoryScores = new HashMap<>();

        // 1. 从行为数据统计分类偏好
        for (UserBehaviorSummary beh : getReaderBehaviors(readerId)) {
            Book book = bookDao.getBook(beh.bookId);
            if (book == null) continue;
            categoryScores.merge(book.getClassId(), getBehaviorWeight(beh.type), Double::sum);
        }

        // 2. 从借阅记录统计（如果行为数据不够）
        if (categoryScores.isEmpty()) {
            for (Lend lend : lendDao.myLendList(readerId)) {
                Book book = bookDao.getBook(lend.getBookId());
                if (book != null) {
                    categoryScores.merge(book.getClassId(), 3.0, Double::sum);
                }
            }
        }

        // 3. 从收藏统计
        if (categoryScores.isEmpty()) {
            for (Favorite fav : favoriteDao.listByReader(readerId)) {
                Book book = bookDao.getBook(fav.getBookId());
                if (book != null) {
                    categoryScores.merge(book.getClassId(), 4.0, Double::sum);
                }
            }
        }

        if (categoryScores.isEmpty()) return new ArrayList<>();

        // 按总分排序，取 Top 3 分类
        List<Map.Entry<Integer, Double>> sorted = new ArrayList<>(categoryScores.entrySet());
        sorted.sort((a, b) -> Double.compare(b.getValue(), a.getValue()));
        List<Integer> topCategories = sorted.stream()
                .limit(3).map(Map.Entry::getKey).collect(Collectors.toList());

        // 在这些分类中找热门图书
        List<ScoredBook> result = new ArrayList<>();
        Map<Integer, String> names = getClassNames();
        for (int classId : topCategories) {
            String catName = names.getOrDefault(classId, "该分类");
            for (Book book : bookDao.getAllBooks()) {
                if (book.getClassId() != classId) continue;
                if (excludeIds.contains(book.getBookId())) continue;
                if (result.stream().anyMatch(sb -> sb.book.getBookId() == book.getBookId())) continue;

                double score = categoryScores.getOrDefault(classId, 0.0) * CATEGORY_WEIGHT
                        + book.getRecommendFlag() * 0.1;
                String reason = "📚 你借阅过" + catName + "类图书";
                result.add(new ScoredBook(book, score, reason));
                if (result.size() >= limit) break;
            }
            if (result.size() >= limit) break;
        }

        result.sort((a, b) -> Double.compare(b.score, a.score));
        return result.size() > limit ? result.subList(0, limit) : result;
    }

    // ================================================================
    //  策略二：向量相似度（30%）
    // ================================================================

    private List<ScoredBook> recommendByVector(long readerId, Set<Long> excludeIds, int limit) {
        if (!embeddingUtil.isConfigured()) return new ArrayList<>();

        List<Long> likedBookIds = getLikedBookIds(readerId);
        if (likedBookIds.isEmpty()) return new ArrayList<>();

        float[] userVector = buildUserPreferenceVector(likedBookIds);
        if (userVector == null) return new ArrayList<>();

        List<Map<String, Object>> similarBooks = embeddingService.searchByVector(userVector, limit * 3);
        List<ScoredBook> result = new ArrayList<>();
        for (Map<String, Object> item : similarBooks) {
            long bookId = ((Number) item.get("bookId")).longValue();
            if (excludeIds.contains(bookId)) continue;

            Book book = bookDao.getBook(bookId);
            if (book == null) continue;
            double sim = ((Number) item.getOrDefault("score", 0.0)).doubleValue();
            result.add(new ScoredBook(book, sim * VECTOR_WEIGHT, "🧠 内容相似推荐"));
            if (result.size() >= limit) break;
        }
        return result;
    }

    private float[] buildUserPreferenceVector(List<Long> bookIds) {
        List<float[]> vectors = new ArrayList<>();
        for (long bookId : bookIds) {
            com.library.bean.BookEmbedding be = bookEmbeddingDao.getByBookId(bookId);
            if (be != null) {
                float[] vec = embeddingUtil.jsonToVector(be.getEmbedding());
                if (vec != null) vectors.add(vec);
            }
        }
        if (vectors.isEmpty()) return null;
        int dim = vectors.get(0).length;
        float[] avg = new float[dim];
        for (float[] vec : vectors) {
            for (int i = 0; i < dim; i++) avg[i] += vec[i];
        }
        for (int i = 0; i < dim; i++) avg[i] /= vectors.size();
        return avg;
    }

    // ================================================================
    //  策略三：协同过滤（25%）— 同分类/同作者
    // ================================================================

    private List<ScoredBook> recommendByCollaborative(long readerId, Set<Long> excludeIds, int limit) {
        List<Long> myBookIds = getBorrowedBookIds(readerId);
        if (myBookIds.isEmpty()) {
            myBookIds = getLikedBookIds(readerId);
        }
        if (myBookIds.isEmpty()) return new ArrayList<>();

        Set<String> topAuthors = new HashSet<>();
        Set<Integer> topClasses = new HashSet<>();
        Map<Integer, Integer> classCount = new HashMap<>();

        for (long bid : myBookIds) {
            Book b = bookDao.getBook(bid);
            if (b == null) continue;
            if (b.getAuthor() != null && !b.getAuthor().isEmpty()) {
                topAuthors.add(b.getAuthor());
            }
            topClasses.add(b.getClassId());
            classCount.merge(b.getClassId(), 1, Integer::sum);
        }

        // 找出读者最常借的分类（显示用）
        int primaryClassId = -1;
        int maxCnt = 0;
        for (Map.Entry<Integer, Integer> e : classCount.entrySet()) {
            if (e.getValue() > maxCnt) {
                maxCnt = e.getValue();
                primaryClassId = e.getKey();
            }
        }
        Map<Integer, String> names = getClassNames();
        String primaryClassName = primaryClassId >= 0 ? names.getOrDefault(primaryClassId, "") : "";

        List<ScoredBook> result = new ArrayList<>();
        for (Book book : bookDao.getAllBooks()) {
            if (excludeIds.contains(book.getBookId())) continue;
            if (result.stream().anyMatch(sb -> sb.book.getBookId() == book.getBookId())) continue;

            double score = 0;
            List<String> reasons = new ArrayList<>();

            if (topAuthors.contains(book.getAuthor())) {
                score += 0.35;
                reasons.add("✍️ 同作者");
            }
            if (topClasses.contains(book.getClassId())) {
                score += 0.20;
            }
            if (book.getRecommendFlag() > 0) {
                score += 0.10;
            }

            if (score > 0) {
                score *= COLLAB_WEIGHT;
                String reason;
                if (!reasons.isEmpty()) {
                    reason = String.join(" · ", reasons);
                } else if (!primaryClassName.isEmpty()) {
                    reason = "📖 你借过" + primaryClassName + "类图书";
                } else {
                    reason = "📖 你可能也会喜欢";
                }
                result.add(new ScoredBook(book, score, reason));
                if (result.size() >= limit * 2) break;
            }
        }

        result.sort((a, b) -> Double.compare(b.score, a.score));
        return result.size() > limit ? result.subList(0, limit) : result;
    }

    // ================================================================
    //  合并排序
    // ================================================================

    private List<Map<String, Object>> mergeAndRank(List<ScoredBook> catRecs,
                                                    List<ScoredBook> vecRecs,
                                                    List<ScoredBook> collabRecs,
                                                    int limit) {
        // 1. 各策略分数归一化到 [0,1]
        normalizeScores(catRecs);
        normalizeScores(vecRecs);
        normalizeScores(collabRecs);

        List<RecommendationSource> sources = new ArrayList<>();
        if (!catRecs.isEmpty()) sources.add(new RecommendationSource(catRecs, CATEGORY_WEIGHT));
        if (!vecRecs.isEmpty()) sources.add(new RecommendationSource(vecRecs, VECTOR_WEIGHT));
        if (!collabRecs.isEmpty()) sources.add(new RecommendationSource(collabRecs, COLLAB_WEIGHT));
        if (sources.isEmpty()) return new ArrayList<>();

        // 2. 轮询各策略取书，保证多样性
        Map<Long, ScoredBook> merged = new LinkedHashMap<>();
        Set<Long> seen = new HashSet<>();
        int[] idx = new int[sources.size()];
        for (int round = 0; seen.size() < limit; round++) {
            boolean added = false;
            for (int si = 0; si < sources.size(); si++) {
                RecommendationSource source = sources.get(si);
                while (idx[si] < source.books.size()) {
                    ScoredBook sb = source.books.get(idx[si]++);
                    if (!seen.contains(sb.book.getBookId())) {
                        sb.score = (sb.score / 100.0) * source.weight;
                        seen.add(sb.book.getBookId());
                        merged.merge(sb.book.getBookId(), sb, (a, b) ->
                                new ScoredBook(a.book, a.score + b.score, a.reason + " · " + b.reason));
                        added = true;
                        break;
                    }
                }
            }
            if (!added) break;
        }

        List<ScoredBook> all = new ArrayList<>(merged.values());
        all.sort((a, b) -> Double.compare(b.score, a.score));
        if (all.size() > limit) all = all.subList(0, limit);

        List<Map<String, Object>> result = new ArrayList<>();
        for (ScoredBook sb : all) {
            Map<String, Object> item = bookToMap(sb.book);
            item.put("reason", sb.reason);
            item.put("score", Math.round(sb.score * 100) / 100.0);
            result.add(item);
        }
        return result;
    }

    /**
     * 将列表中分数归一化到 [0, 100]。
     */
    private void normalizeScores(List<ScoredBook> list) {
        if (list == null || list.isEmpty()) return;
        double max = 0;
        for (ScoredBook sb : list) {
            if (sb.score > max) max = sb.score;
        }
        if (max > 0) {
            for (ScoredBook sb : list) {
                sb.score = sb.score / max * 100.0;
            }
        }
    }

    // ================================================================
    //  辅助方法
    // ================================================================

    private Set<Long> getInteractedBookIds(long readerId) {
        Set<Long> ids = new HashSet<>();
        for (Lend lend : lendDao.myLendList(readerId)) ids.add(lend.getBookId());
        for (Favorite fav : favoriteDao.listByReader(readerId)) ids.add(fav.getBookId());
        return ids;
    }

    private List<Long> getBorrowedBookIds(long readerId) {
        List<Long> ids = new ArrayList<>();
        for (Lend lend : lendDao.myLendList(readerId)) ids.add(lend.getBookId());
        return ids;
    }

    private List<Long> getLikedBookIds(long readerId) {
        Set<Long> ids = new LinkedHashSet<>();
        for (Favorite fav : favoriteDao.listByReader(readerId)) ids.add(fav.getBookId());
        for (Lend lend : lendDao.myLendList(readerId)) ids.add(lend.getBookId());
        return new ArrayList<>(ids);
    }

    private List<UserBehaviorSummary> getReaderBehaviors(long readerId) {
        List<UserBehaviorSummary> list = new ArrayList<>();
        try {
            List<com.library.bean.UserBehavior> recent = behaviorDao.listRecent(readerId, 50);
            for (com.library.bean.UserBehavior b : recent) {
                if (b.getBookId() != null) {
                    list.add(new UserBehaviorSummary(b.getBookId(), b.getBehaviorType()));
                }
            }
        } catch (Exception ignored) {}
        return list;
    }

    private double getBehaviorWeight(String type) {
        if (type == null) return 0.5;
        switch (type) {
            case "FAVORITE": return 4.0;
            case "BORROW":   return 3.0;
            case "RATING":   return 2.5;
            case "REVIEW":   return 2.0;
            case "VIEW":     return 1.0;
            default:         return 0.5;
        }
    }

    private Map<String, Object> bookToMap(Book book) {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("bookId", book.getBookId());
        map.put("name", book.getName());
        map.put("author", book.getAuthor() != null ? book.getAuthor() : "");
        map.put("publish", book.getPublish() != null ? book.getPublish() : "");
        map.put("className", book.getClassName() != null ? book.getClassName() : "");
        return map;
    }

    private static class ScoredBook {
        final Book book;
        double score;
        final String reason;

        ScoredBook(Book book, double score, String reason) {
            this.book = book;
            this.score = score;
            this.reason = reason;
        }
    }

    private static class RecommendationSource {
        final List<ScoredBook> books;
        final double weight;

        RecommendationSource(List<ScoredBook> books, double weight) {
            this.books = books;
            this.weight = weight;
        }
    }

    private static class UserBehaviorSummary {
        final long bookId;
        final String type;

        UserBehaviorSummary(long bookId, String type) {
            this.bookId = bookId;
            this.type = type;
        }
    }
}
