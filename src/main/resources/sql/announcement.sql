-- =========================================
-- 公告管理模块
-- =========================================

CREATE TABLE IF NOT EXISTS announcement (
    ann_id BIGSERIAL PRIMARY KEY,
    title VARCHAR(128) NOT NULL,
    content TEXT NOT NULL,
    publisher_id BIGINT,
    publisher_name VARCHAR(64),
    target_roles VARCHAR(64) NOT NULL DEFAULT 'ALL',
    status VARCHAR(16) NOT NULL DEFAULT 'PUBLISHED',
    publish_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    update_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT ck_announcement_status CHECK (status IN ('DRAFT', 'PUBLISHED'))
);

COMMENT ON TABLE announcement IS '公告表';
COMMENT ON COLUMN announcement.status IS '公告状态：DRAFT-草稿 / PUBLISHED-已发布';

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_attribute
        WHERE attrelid = 'announcement'::regclass
          AND attname = 'target_roles'
          AND NOT attisdropped
    ) THEN
        ALTER TABLE announcement ADD COLUMN target_roles VARCHAR(64) NOT NULL DEFAULT 'ALL';
    END IF;
END $$;

COMMENT ON COLUMN announcement.target_roles IS '接收对象：ALL-所有人 / TEACHER-老师 / STUDENT-学生 / ADMIN-管理员，可用逗号组合';
UPDATE announcement SET status = 'DRAFT' WHERE status = 'DISABLED';
ALTER TABLE announcement DROP CONSTRAINT IF EXISTS ck_announcement_status;
ALTER TABLE announcement ADD CONSTRAINT ck_announcement_status CHECK (status IN ('DRAFT', 'PUBLISHED'));

CREATE INDEX IF NOT EXISTS idx_announcement_status_time ON announcement(status, publish_time DESC);

INSERT INTO announcement(title, content, publisher_name, status)
SELECT '图书馆系统公告', '欢迎使用图书管理系统。后续借阅规则、系统维护和重要通知会在此处发布。', '系统管理员', 'PUBLISHED'
WHERE NOT EXISTS (
    SELECT 1 FROM announcement WHERE title = '图书馆系统公告'
);

INSERT INTO announcement(title, content, publisher_name, status)
SELECT '借阅提醒', '请读者关注个人借阅记录和到期时间，及时归还图书，避免产生逾期记录。', '系统管理员', 'PUBLISHED'
WHERE NOT EXISTS (
    SELECT 1 FROM announcement WHERE title = '借阅提醒'
);

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'library_app') THEN
        GRANT SELECT, INSERT, UPDATE, DELETE ON announcement TO library_app;
        GRANT USAGE, SELECT ON SEQUENCE announcement_ann_id_seq TO library_app;
    END IF;
END $$;
