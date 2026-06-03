-- =========================================
-- LibrarySystem 模块 2.6：系统日志表
-- 记录管理员/馆员/读者的关键操作日志
-- =========================================

SET client_encoding = 'UTF8';

CREATE TABLE IF NOT EXISTS sys_log (
    log_id        BIGSERIAL PRIMARY KEY,
    log_type      VARCHAR(32)  NOT NULL,                  -- LOGIN / BORROW / RETURN / RESERVE / BOOK_MGMT / READER_MGMT / LENDER_MGMT / ROLE_MGMT / LIBRARIAN_MGMT / SYSTEM / BACKUP
    user_type     VARCHAR(16)  NOT NULL,                  -- ADMIN / LIBRARIAN / READER / SYSTEM
    user_id       BIGINT,
    username      VARCHAR(64),
    action        VARCHAR(128) NOT NULL,                  -- 操作描述,如 "新增角色 TEST_ROLE"
    target_type   VARCHAR(32),                            -- BOOK / READER / ROLE / LIBRARIAN / FILE
    target_id     BIGINT,
    detail        TEXT,                                   -- 详细信息(JSON 或文本)
    ip_address    VARCHAR(64),
    status        VARCHAR(16)  DEFAULT 'SUCCESS',         -- SUCCESS / FAIL
    error_msg     TEXT,
    create_time   TIMESTAMP    DEFAULT current_timestamp
);

COMMENT ON TABLE  sys_log IS '系统操作日志表';
COMMENT ON COLUMN sys_log.log_type IS '操作类型:LOGIN/BORROW/RETURN/RESERVE/BOOK_MGMT/READER_MGMT/ROLE_MGMT/LIBRARIAN_MGMT/SYSTEM/BACKUP';
COMMENT ON COLUMN sys_log.user_type IS '操作用户类型:ADMIN/LIBRARIAN/READER/SYSTEM';
COMMENT ON COLUMN sys_log.status IS '执行结果:SUCCESS/FAIL';
COMMENT ON COLUMN sys_log.create_time IS '操作时间';

CREATE INDEX IF NOT EXISTS idx_log_type     ON sys_log(log_type);
CREATE INDEX IF NOT EXISTS idx_log_user     ON sys_log(user_id);
CREATE INDEX IF NOT EXISTS idx_log_create   ON sys_log(create_time DESC);
CREATE INDEX IF NOT EXISTS idx_log_target   ON sys_log(target_type, target_id);
