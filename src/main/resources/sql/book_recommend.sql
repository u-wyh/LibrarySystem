-- =========================================
-- 书籍推荐模块
-- 管理员可标记首页推荐图书，读者首页展示推荐书籍。
-- =========================================

SET client_encoding = 'UTF8';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'book_info' AND column_name = 'is_recommended'
    ) THEN
        ALTER TABLE book_info ADD COLUMN is_recommended INTEGER NOT NULL DEFAULT 0;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'book_info' AND column_name = 'recommend_time'
    ) THEN
        ALTER TABLE book_info ADD COLUMN recommend_time TIMESTAMP;
    END IF;

    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'book_info' AND column_name = 'is_new'
    ) THEN
        EXECUTE 'UPDATE book_info SET is_new = 0';
        COMMENT ON COLUMN book_info.is_new IS '历史兼容字段：当前系统不再使用新书标记';
    END IF;
END $$;

COMMENT ON COLUMN book_info.is_recommended IS '是否推荐：1-首页推荐 / 0-普通';
COMMENT ON COLUMN book_info.recommend_time IS '推荐标记更新时间，用于首页排序';

UPDATE book_info
SET is_recommended = 1,
    recommend_time = current_timestamp
WHERE isbn IN (
    '9787111604365',
    '9787111573692',
    '9787111375296',
    '9787302423287',
    '9787115598110',
    '9787115583864'
);

CREATE INDEX IF NOT EXISTS idx_book_recommend ON book_info(is_recommended, recommend_time DESC);
