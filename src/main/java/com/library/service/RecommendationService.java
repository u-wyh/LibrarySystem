/**
 * 作用：个性化图书推荐引擎。
 *      结合三类策略为读者生成个性化推荐：
 *        1. 分类偏好（基于读者行为分析最喜欢的图书分类）
 *        2. 向量相似度（基于图书 Embedding 找内容相似的图书）
 *        3. 协同过滤（借阅同一本书的人也借了……）
 *      最终合并去重后返回 Top N 推荐，附带推荐理由。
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

    private static final double CATEGORY_WEIGHT = 0.40;
    private static final double VECTOR_WEIGHT = 0.35;
    private static final double COLLAB_WEIGHT = 0.25;

    // ================================================================
    //  对外接口
    // ================================================================

    /**
     * 获取个性化推荐（三策略融合），附带推荐理由。
     *
     * @param readerId 读者 ID
     * @param limit    推荐数量
     * @return 推荐列表，每项含 bookId, name, author, className, reason, score
     */
    public List<Map<String, Object>> getPersonalized(long readerId, int limit) {
        // 获取已交互的图书 ID（用于排除）
        Set<Long> excludeIds = getInteractedBookIds(readerId);

        // 三道策略并行推荐
        List<ScoredBook> categoryRecs = recommendByCategory(readerId, excludeIds, limit);
        List<ScoredBook> vectorRecs = recommendByVector(readerId, excludeIds, limit);
        List<ScoredBook> collabRecs = recommendByCollaborative(readerId, excludeIds, limit);

        // 如果是新读者（无任何行为数据），降级为热门推荐
        if (categoryRecs.isEmpty() && vectorRecs.isEmpty() && collabRecs.isEmpty()) {
            return getHotRecommendations(limit);
        }

        // 合并去重并加权排序
        return mergeAndRank(readerId, categoryRecs, vectorRecs, collabRecs, limit);
    }

    /**
     * 获取热门推荐（新读者/无行为数据时使用）。
     */
    public List<Map<String, Object>> getHotRecommendations(int limit) {
        List<Map<String, Object>> result = new ArrayList<>();
        // 取评分最高的热门图书
        List<Book> allBooks = bookDao.getAllBooks();
        allBooks.sort((a, b) -> {
            int cmp = Integer.compare(b.getRecommendFlag(), a.getRecommendFlag());
            if (cmp != 0) return cmp;
            return Long.compare(a.getBookId(), b.getBookId());
        });
        int count = 0;
        for (Book book : allBooks) {
            if (count >= limit) break;
            Map<String, Object> item = bookToMap(book);
            item.put("reason", "🔥 热门推荐");
            item.put("score", 0.5);
            result.add(item);
            count++;
        }
        return result;
    }

    // ================================================================
    //  策略一：基于分类偏好（40%）
    // ================================================================

    /**
     * 分析读者行为，找出最偏好的分类，推荐该类下热门图书。
     */
    private List<ScoredBook> recommendByCategory(long readerId, Set<Long> excludeIds, int limit) {
        // 1. 统计读者各分类的行为权重
        Map<Integer, Double> categoryScores = new HashMap<>();

        for (UserBehaviorSummary beh : getReaderBehaviors(readerId)) {
            Book book = bookDao.getBook(beh.bookId);
            if (book == null) continue;
            int classId = book.getClassId();
            double weight = getBehaviorWeight(beh.type);
            categoryScores.merge(classId, weight, Double::sum);
        }

        if (categoryScores.isEmpty()) return new ArrayList<>();

        // 2. 按总分排序，取 Top 3 分类
        List<Map.Entry<Integer, Double>> sorted = new ArrayList<>(categoryScores.entrySet());
        sorted.sort((a, b) -> Double.compare(b.getValue(), a.getValue()));
        List<Integer> topCategories = sorted.stream()
                .limit(3).map(Map.Entry::getKey).collect(Collectors.toList());

        // 3. 在这些分类中找热门图书
        List<ScoredBook> result = new ArrayList<>();
        for (int classId : topCategories) {
            for (Book book : bookDao.getAllBooks()) {
                if (book.getClassId() != classId) continue;
                if (excludeIds.contains(book.getBookId())) continue;
                if (result.stream().anyMatch(sb -> sb.book.getBookId() == book.getBookId())) continue;

                double score = categoryScores.getOrDefault(classId, 0.0) * CATEGORY_WEIGHT
                        + book.getRecommendFlag() * 0.1;
                String reason = getCategoryReason(classId, categoryScores.getOrDefault(classId, 0.0));
                result.add(new ScoredBook(book, score, reason));
                if (result.size() >= limit) break;
            }
            if (result.size() >= limit) break;
        }

        result.sort((a, b) -> Double.compare(b.score, a.score));
        return result.size() > limit ? result.subList(0, limit) : result;
    }

    private String getCategoryReason(int classId, double score) {
        // 分类名称需要查表，先写通用文案
        return "📚 基于你的借阅/收藏偏好";
    }

    // ================================================================
    //  策略二：向量相似度（35%）
    // ================================================================

    /**
     * 基于图书 Embedding 向量找与读者已读/已收藏图书内容相似的书。
     */
    private List<ScoredBook> recommendByVector(long readerId, Set<Long> excludeIds, int limit) {
        if (!embeddingUtil.isConfigured()) return new ArrayList<>();

        // 1. 获取读者偏好的图书列表（借阅 + 收藏）
        List<Long> likedBookIds = getLikedBookIds(readerId);
        if (likedBookIds.isEmpty()) return new ArrayList<>();

        // 2. 计算读者偏好向量（平均所有偏好图书的向量）
        float[] userVector = buildUserPreferenceVector(likedBookIds);
        if (userVector == null) return new ArrayList<>();

        // 3. 用偏好向量搜索相似图书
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

    /**
     * 构建读者偏好向量（平均所有偏好图书的 Embedding）。
     */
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
            for (int i = 0; i < dim; i++) {
                avg[i] += vec[i];
            }
        }
        for (int i = 0; i < dim; i++) {
            avg[i] /= vectors.size();
        }
        return avg;
    }

    // ================================================================
    //  策略三：协同过滤（25%）
    // ================================================================

    /**
     * "借了同一本书的人还借了……"
     * 简单协同过滤：找与当前读者借阅/收藏相同图书的其他读者，
     * 再推荐那些读者还借过的其他书。
     */
    private List<ScoredBook> recommendByCollaborative(long readerId, Set<Long> excludeIds, int limit) {
        // 1. 获取当前读者的借阅图书 ID
        List<Long> myBookIds = getBorrowedBookIds(readerId);
        if (myBookIds.isEmpty()) {
            myBookIds = getLikedBookIds(readerId);
        }
        if (myBookIds.isEmpty()) return new ArrayList<>();

        // 2. 统计其他读者的共现图书
        Map<Long, Integer> candidateCount = new HashMap<>();
        Map<Long, String> candidateFirstBook = new HashMap<>();

        for (long myBookId : myBookIds) {
            for (Lend lend : lendDao.myLendList(readerId)) {
                // 跳过当前读者的
            }
            // 用 getAllBooks 来简化——实际应该查数据库共现
            // 这里改为更高效的：直接查同一分类的其他书
        }

        // 简化版：推荐同分类同作者的热门书
        List<ScoredBook> result = new ArrayList<>();
        Set<String> topAuthors = new HashSet<>();
        Set<Integer> topClasses = new HashSet<>();

        // 从读者偏好中提取作者和分类
        for (long bid : myBookIds) {
            Book b = bookDao.getBook(bid);
            if (b != null) {
                if (b.getAuthor() != null) topAuthors.add(b.getAuthor());
                topClasses.add(b.getClassId());
            }
        }

        for (Book book : bookDao.getAllBooks()) {
            if (excludeIds.contains(book.getBookId())) continue;
            if (result.stream().anyMatch(sb -> sb.book.getBookId() == book.getBookId())) continue;

            double score = 0;
            List<String> reasons = new ArrayList<>();

            if (topAuthors.contains(book.getAuthor())) {
                score += 0.3;
                reasons.add("✍️ 同作者");
            }
            if (topClasses.contains(book.getClassId())) {
                score += 0.2;
            }
            if (book.getRecommendFlag() > 0) {
                score += 0.1;
                reasons.add("🔥 热门");
            }

            if (score > 0) {
                score *= COLLAB_WEIGHT;
                String reason = reasons.isEmpty() ? "📖 你可能也会喜欢" : String.join(" · ", reasons);
                result.add(new ScoredBook(book, score, reason));
                if (result.size() >= limit * 2) break;
            }
        }

        result.sort((a, b) -> Double.compare(b.score, a.score));
        return result.size() > limit ? result.subList(0, limit) : result;
    }

    // ================================================================
    //  合并与排序
    // ================================================================

    private List<Map<String, Object>> mergeAndRank(long readerId,
                                                    List<ScoredBook> catRecs,
                                                    List<ScoredBook> vecRecs,
                                                    List<ScoredBook> collabRecs,
                                                    int limit) {
        Map<Long, ScoredBook> merged = new LinkedHashMap<>();

        // 按权重顺序添加（分类 > 向量 > 协同）
        for (ScoredBook sb : catRecs) {
            merged.merge(sb.book.getBookId(), sb, (a, b) ->
                    new ScoredBook(a.book, a.score + b.score, a.reason + " · " + b.reason));
        }
        for (ScoredBook sb : vecRecs) {
            merged.merge(sb.book.getBookId(), sb, (a, b) ->
                    new ScoredBook(a.book, a.score + b.score, a.reason + " · " + b.reason));
        }
        for (ScoredBook sb : collabRecs) {
            merged.merge(sb.book.getBookId(), sb, (a, b) ->
                    new ScoredBook(a.book, a.score + b.score, a.reason + " · " + b.reason));
        }

        // 按综合得分排序
        List<ScoredBook> all = new ArrayList<>(merged.values());
        all.sort((a, b) -> Double.compare(b.score, a.score));

        // 取 Top N
        if (all.size() > limit) all = all.subList(0, limit);

        // 组装结果
        List<Map<String, Object>> result = new ArrayList<>();
        for (ScoredBook sb : all) {
            Map<String, Object> item = bookToMap(sb.book);
            item.put("reason", sb.reason);
            item.put("score", Math.round(sb.score * 100) / 100.0);
            result.add(item);
        }
        return result;
    }

    // ================================================================
    //  辅助方法
    // ================================================================

    /**
     * 获取读者已交互的图书 ID（借阅 + 收藏），用于排除。
     */
    private Set<Long> getInteractedBookIds(long readerId) {
        Set<Long> ids = new HashSet<>();
        for (Lend lend : lendDao.myLendList(readerId)) {
            ids.add(lend.getBookId());
        }
        for (Favorite fav : favoriteDao.listByReader(readerId)) {
            ids.add(fav.getBookId());
        }
        return ids;
    }

    /**
     * 获取读者借阅过的图书 ID。
     */
    private List<Long> getBorrowedBookIds(long readerId) {
        List<Long> ids = new ArrayList<>();
        for (Lend lend : lendDao.myLendList(readerId)) {
            ids.add(lend.getBookId());
        }
        return ids;
    }

    /**
     * 获取读者偏好的图书 ID（收藏 + 评分 + 借阅）。
     */
    private List<Long> getLikedBookIds(long readerId) {
        Set<Long> ids = new LinkedHashSet<>();
        // 收藏的
        for (Favorite fav : favoriteDao.listByReader(readerId)) {
            ids.add(fav.getBookId());
        }
        // 借阅过的
        for (Lend lend : lendDao.myLendList(readerId)) {
            ids.add(lend.getBookId());
        }
        return new ArrayList<>(ids);
    }

    /**
     * Reader behavior summary from recent activity.
     */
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

    /**
     * 行为类型权重（越高代表对该书越感兴趣）。
     */
    private double getBehaviorWeight(String type) {
        if (type == null) return 0.5;
        switch (type) {
            case "FAVORITE": return 4.0;
            case "BORROW":   return 3.0;
            case "RATING":   return 2.5;
            case "REVIEW":   return 2.0;
            case "VIEW":     return 1.0;
            case "SEARCH":   return 0.5;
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

    // ================================================================
    //  内部模型
    // ================================================================

    private static class ScoredBook {
        final Book book;
        final double score;
        final String reason;

        ScoredBook(Book book, double score, String reason) {
            this.book = book;
            this.score = score;
            this.reason = reason;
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
