-- =========================================
-- LibrarySystem 扩展业务表（模块 1.1）
-- 执行前请先连接到目标库，推荐在 migration_v2.sql 中统一执行
-- =========================================

SET client_encoding = 'UTF8';

-- 安全清理（仅用于独立执行，migration_v2 中会统一控制顺序）
DROP TABLE IF EXISTS reader_annual_report CASCADE;
DROP TABLE IF EXISTS book_purchase_suggestion CASCADE;
DROP TABLE IF EXISTS message_box CASCADE;
DROP TABLE IF EXISTS book_reviews CASCADE;
DROP TABLE IF EXISTS fine_record CASCADE;
DROP TABLE IF EXISTS reader_credit CASCADE;
DROP TABLE IF EXISTS book_reservation CASCADE;

-- =========================================
-- 1. 预约排队表 book_reservation
-- 用于图书全部借出时读者的预约排队，归还时自动锁定通知
-- =========================================
CREATE TABLE book_reservation (
    resv_id      BIGSERIAL PRIMARY KEY,
    book_id      BIGINT NOT NULL,
    reader_id    BIGINT NOT NULL,
    resv_date    TIMESTAMP DEFAULT current_timestamp,
    status       VARCHAR(16) DEFAULT '排队中'
                 CHECK (status IN ('排队中', '已锁定', '已完成', '已取消', '已过期')),
    queue_no     INTEGER,
    lock_expire  TIMESTAMP,
    CONSTRAINT fk_resv_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_resv_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE
);

COMMENT ON TABLE book_reservation IS '图书预约排队表';
COMMENT ON COLUMN book_reservation.status IS '排队中/已锁定/已完成/已取消/已过期';
COMMENT ON COLUMN book_reservation.queue_no IS '排队序号';
COMMENT ON COLUMN book_reservation.lock_expire IS '锁定过期时间（锁定后48小时内有效）';

-- =========================================
-- 8. 预约唯一约束：防止同一读者对同一本书重复预约
-- =========================================
CREATE UNIQUE INDEX uq_resv_active_reader_book
  ON book_reservation(book_id, reader_id)
  WHERE status IN ('排队中', '已锁定');

-- =========================================
-- 2. 信用分表 reader_credit
-- 初始 100 分，按时还书加分，违规扣分；<60 冻结，>=90 特权
-- =========================================
CREATE TABLE reader_credit (
    reader_id       BIGINT PRIMARY KEY,
    credit_score    INTEGER DEFAULT 100
                    CHECK (credit_score >= 0 AND credit_score <= 120),
    total_borrowed  INTEGER DEFAULT 0,
    total_returned  INTEGER DEFAULT 0,
    total_fined     NUMERIC(10, 2) DEFAULT 0,
    credit_level    VARCHAR(16) DEFAULT '正常'
                    CHECK (credit_level IN ('正常', '冻结', '特权')),
    update_time     TIMESTAMP DEFAULT current_timestamp,
    CONSTRAINT fk_credit_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE
);

COMMENT ON TABLE reader_credit IS '读者信用分表';
COMMENT ON COLUMN reader_credit.credit_score IS '信用分（0-120）：初始100，>=90特权，<60冻结';
COMMENT ON COLUMN reader_credit.credit_level IS '信用等级：正常/冻结/特权';

-- =========================================
-- 3. 罚单表 fine_record
-- 存储逾期罚款、遗失赔款等记录
-- =========================================
CREATE TABLE fine_record (
    fine_id       BIGSERIAL PRIMARY KEY,
    reader_id     BIGINT NOT NULL,
    lend_ser_num  BIGINT,
    fine_amount   NUMERIC(10, 2) NOT NULL,
    fine_reason   VARCHAR(128),
    fine_date     TIMESTAMP DEFAULT current_timestamp,
    paid_status   INTEGER DEFAULT 0
                  CHECK (paid_status IN (0, 1, 2)),
    CONSTRAINT fk_fine_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_fine_lend FOREIGN KEY (lend_ser_num) REFERENCES lend_list(ser_num) ON DELETE SET NULL
);

COMMENT ON TABLE fine_record IS '罚单记录表';
COMMENT ON COLUMN fine_record.paid_status IS '支付状态：0-未缴纳 1-已缴纳 2-已减免';

-- =========================================
-- 4. 图书短评表 book_reviews
-- 读者对图书的评分（1-5星）与文字评价
-- =========================================
CREATE TABLE book_reviews (
    review_id    BIGSERIAL PRIMARY KEY,
    book_id      BIGINT NOT NULL,
    reader_id    BIGINT NOT NULL,
    rating       INTEGER NOT NULL
                 CHECK (rating >= 1 AND rating <= 5),
    content      TEXT,
    review_date  TIMESTAMP DEFAULT current_timestamp,
    status       INTEGER DEFAULT 1
                 CHECK (status IN (0, 1)),
    CONSTRAINT fk_review_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT fk_review_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT uq_review_unique UNIQUE (book_id, reader_id)
);

COMMENT ON TABLE book_reviews IS '图书短评表';
COMMENT ON COLUMN book_reviews.rating IS '评分（1-5星）';
COMMENT ON COLUMN book_reviews.status IS '状态：0-隐藏 1-显示（馆员审核控制）';

-- =========================================
-- 5. 消息通知表 message_box
-- 催还通知、到馆通知、系统通知
-- =========================================
CREATE TABLE message_box (
    msg_id       BIGSERIAL PRIMARY KEY,
    reader_id    BIGINT,
    title        VARCHAR(128) NOT NULL,
    content      TEXT,
    msg_type     VARCHAR(32) NOT NULL
                 CHECK (msg_type IN ('OVERDUE_REMIND', 'PICKUP_NOTICE', 'SYSTEM_NOTICE', 'FINE_NOTICE')),
    is_read      INTEGER DEFAULT 0
                 CHECK (is_read IN (0, 1)),
    create_date  TIMESTAMP DEFAULT current_timestamp,
    CONSTRAINT fk_msg_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE
);

COMMENT ON TABLE message_box IS '消息通知表';
COMMENT ON COLUMN message_box.msg_type IS '消息类型：OVERDUE_REMIND-催还 / PICKUP_NOTICE-到馆 / SYSTEM_NOTICE-系统 / FINE_NOTICE-罚款';
COMMENT ON COLUMN message_box.is_read IS '是否已读：0-未读 1-已读';

-- =========================================
-- 6. 图书荐购表 book_purchase_suggestion
-- 读者提交购书建议，馆员审核
-- =========================================
CREATE TABLE book_purchase_suggestion (
    sugg_id       BIGSERIAL PRIMARY KEY,
    reader_id     BIGINT NOT NULL,
    book_name     VARCHAR(100) NOT NULL,
    isbn          VARCHAR(32),
    author        VARCHAR(100),
    publisher     VARCHAR(100),
    reason        TEXT,
    status        INTEGER DEFAULT 0
                  CHECK (status IN (0, 1, 2)),
    audit_opinion VARCHAR(256),
    audit_operator VARCHAR(64),
    auditor_id    BIGINT,
    create_date   TIMESTAMP DEFAULT current_timestamp,
    audit_date    TIMESTAMP,
    CONSTRAINT fk_sugg_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_sugg_auditor FOREIGN KEY (auditor_id) REFERENCES admin(admin_id) ON DELETE SET NULL
);

COMMENT ON TABLE book_purchase_suggestion IS '图书荐购表';
COMMENT ON COLUMN book_purchase_suggestion.status IS '审核状态：0-待审核 1-已通过 2-已驳回';
COMMENT ON COLUMN book_purchase_suggestion.audit_opinion IS '馆员或管理员处理意见';
COMMENT ON COLUMN book_purchase_suggestion.audit_operator IS '处理人名称，兼容管理员和馆员';

-- =========================================
-- 7. 年度阅读报告表 reader_annual_report
-- 每年初/末生成读者阅读报告，含统计与雷达图数据
-- =========================================
CREATE TABLE reader_annual_report (
    report_id           BIGSERIAL PRIMARY KEY,
    reader_id           BIGINT NOT NULL,
    year                INTEGER NOT NULL,
    total_borrowed      INTEGER DEFAULT 0,
    total_returned      INTEGER DEFAULT 0,
    category_stats_json TEXT,
    monthly_stats_json  TEXT,
    radar_data_json     TEXT,
    recommend_books_json TEXT,
    create_date         TIMESTAMP DEFAULT current_timestamp,
    CONSTRAINT fk_report_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT uq_report_year UNIQUE (reader_id, year)
);

COMMENT ON TABLE reader_annual_report IS '年度阅读报告表';
COMMENT ON COLUMN reader_annual_report.category_stats_json IS '分类借阅统计(JSON)';
COMMENT ON COLUMN reader_annual_report.monthly_stats_json IS '月度借阅趋势(JSON)';
COMMENT ON COLUMN reader_annual_report.radar_data_json IS '雷达图画像数据(JSON)';
COMMENT ON COLUMN reader_annual_report.recommend_books_json IS '推荐图书列表(JSON)';
