SET client_encoding = 'UTF8';

CREATE TABLE IF NOT EXISTS notification (
    notification_id BIGSERIAL PRIMARY KEY,
    reader_id       BIGINT NOT NULL,
    ser_num         BIGINT,
    book_id         BIGINT,
    title           VARCHAR(128) NOT NULL,
    content         TEXT NOT NULL,
    notice_type     VARCHAR(32) NOT NULL,
    unique_key      VARCHAR(128) NOT NULL UNIQUE,
    status          VARCHAR(16) NOT NULL DEFAULT 'NEW',
    due_date        TIMESTAMP,
    create_time     TIMESTAMP DEFAULT current_timestamp,
    sent_time       TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_notification_reader_time ON notification(reader_id, create_time DESC);
CREATE INDEX IF NOT EXISTS idx_notification_type_status ON notification(notice_type, status);

COMMENT ON TABLE notification IS '借阅到期/逾期提醒记录表';
COMMENT ON COLUMN notification.notice_type IS 'DUE_SOON-即将到期 / OVERDUE_REMIND-逾期提醒';
