-- =========================================
-- 2026-07-14 人员C：用户兴趣画像
-- 根据借阅、收藏、评分评论和行为记录生成读者画像快照。
-- =========================================

CREATE TABLE IF NOT EXISTS user_profile (
    reader_id            BIGINT PRIMARY KEY,
    preferred_categories VARCHAR(512) DEFAULT '暂无明显偏好',
    favorite_authors     VARCHAR(512) DEFAULT '暂无',
    borrow_count         INTEGER NOT NULL DEFAULT 0,
    favorite_count       INTEGER NOT NULL DEFAULT 0,
    review_count         INTEGER NOT NULL DEFAULT 0,
    rating_count         INTEGER NOT NULL DEFAULT 0,
    search_count         INTEGER NOT NULL DEFAULT 0,
    view_count           INTEGER NOT NULL DEFAULT 0,
    average_rating       NUMERIC(3, 1) NOT NULL DEFAULT 0,
    active_score         INTEGER NOT NULL DEFAULT 0,
    active_level         VARCHAR(16) NOT NULL DEFAULT '暂无行为',
    last_active_time     TIMESTAMP,
    update_time          TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT fk_user_profile_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE
);

COMMENT ON TABLE user_profile IS '人员C：用户兴趣画像快照表';
COMMENT ON COLUMN user_profile.preferred_categories IS '偏好分类，按借阅次数聚合';
COMMENT ON COLUMN user_profile.favorite_authors IS '常借作者，按借阅次数聚合';
COMMENT ON COLUMN user_profile.active_score IS '活跃度分数：借阅、收藏、评论评分、搜索浏览综合计算';
COMMENT ON COLUMN user_profile.active_level IS '活跃等级：高活跃/中活跃/低活跃/暂无行为';

CREATE INDEX IF NOT EXISTS idx_user_profile_score ON user_profile(active_score DESC);
CREATE INDEX IF NOT EXISTS idx_user_profile_level ON user_profile(active_level);
