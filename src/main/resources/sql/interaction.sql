-- =========================================
-- 2026-07-13 人员B：图书互动模块
-- 收藏、评论、评分与读者行为数据
-- =========================================

CREATE TABLE IF NOT EXISTS favorite (
    favorite_id BIGSERIAL PRIMARY KEY,
    reader_id   BIGINT NOT NULL,
    book_id     BIGINT NOT NULL,
    create_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT fk_favorite_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_favorite_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT uq_favorite_reader_book UNIQUE (reader_id, book_id)
);

CREATE TABLE IF NOT EXISTS review (
    review_id   BIGSERIAL PRIMARY KEY,
    reader_id   BIGINT NOT NULL,
    book_id     BIGINT NOT NULL,
    content     VARCHAR(1000) NOT NULL,
    review_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    status      INTEGER NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    CONSTRAINT fk_review_reader_v2 FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_review_book_v2 FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT uq_review_reader_book_v2 UNIQUE (reader_id, book_id)
);

CREATE TABLE IF NOT EXISTS rating (
    rating_id BIGSERIAL PRIMARY KEY,
    reader_id BIGINT NOT NULL,
    book_id   BIGINT NOT NULL,
    score     INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),
    rate_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT fk_rating_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_rating_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT uq_rating_reader_book UNIQUE (reader_id, book_id)
);

CREATE TABLE IF NOT EXISTS user_behavior (
    behavior_id   BIGSERIAL PRIMARY KEY,
    reader_id     BIGINT NOT NULL,
    book_id       BIGINT,
    behavior_type VARCHAR(32) NOT NULL,
    keyword       VARCHAR(256),
    behavior_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT fk_behavior_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_behavior_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE SET NULL,
    CONSTRAINT ck_behavior_type CHECK (behavior_type IN ('SEARCH', 'BORROW', 'FAVORITE', 'UNFAVORITE', 'RATING', 'REVIEW', 'VIEW'))
);

COMMENT ON TABLE favorite IS '人员B：读者图书收藏表';
COMMENT ON TABLE review IS '人员B：读者图书评论表';
COMMENT ON TABLE rating IS '人员B：读者图书评分表';
COMMENT ON TABLE user_behavior IS '人员B：读者图书业务行为记录表';

CREATE INDEX IF NOT EXISTS idx_favorite_book ON favorite(book_id);
CREATE INDEX IF NOT EXISTS idx_review_book_time ON review(book_id, review_time DESC);
CREATE INDEX IF NOT EXISTS idx_rating_book ON rating(book_id);
CREATE INDEX IF NOT EXISTS idx_behavior_reader_time ON user_behavior(reader_id, behavior_time DESC);
CREATE INDEX IF NOT EXISTS idx_behavior_type_time ON user_behavior(behavior_type, behavior_time DESC);

-- 默认演示数据，重复执行脚本时不会重复插入。
INSERT INTO favorite(reader_id, book_id)
SELECT 10000, 1
WHERE EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10000)
  AND EXISTS (SELECT 1 FROM book_info WHERE book_id = 1)
  AND NOT EXISTS (SELECT 1 FROM favorite WHERE reader_id = 10000 AND book_id = 1);

INSERT INTO rating(reader_id, book_id, score)
SELECT 10000, 1, 5
WHERE EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10000)
  AND EXISTS (SELECT 1 FROM book_info WHERE book_id = 1)
  AND NOT EXISTS (SELECT 1 FROM rating WHERE reader_id = 10000 AND book_id = 1);

INSERT INTO review(reader_id, book_id, content)
SELECT 10000, 1, '内容清晰，适合作为入门读物。'
WHERE EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10000)
  AND EXISTS (SELECT 1 FROM book_info WHERE book_id = 1)
  AND NOT EXISTS (SELECT 1 FROM review WHERE reader_id = 10000 AND book_id = 1);

INSERT INTO user_behavior(reader_id, book_id, behavior_type, keyword)
SELECT 10000, 1, 'FAVORITE', NULL
WHERE EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10000)
  AND EXISTS (SELECT 1 FROM book_info WHERE book_id = 1)
  AND NOT EXISTS (
      SELECT 1 FROM user_behavior
      WHERE reader_id = 10000 AND book_id = 1 AND behavior_type = 'FAVORITE'
  );
