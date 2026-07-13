-- =========================================
-- 借阅规则配置模块
-- 老师和学生可配置不同借阅上限、借阅天数、逾期罚金和最低信用分。
-- =========================================

SET client_encoding = 'UTF8';

CREATE TABLE IF NOT EXISTS borrow_rule (
    rule_id          BIGSERIAL PRIMARY KEY,
    reader_type      VARCHAR(16) NOT NULL UNIQUE,
    max_borrow_count INTEGER NOT NULL DEFAULT 5,
    borrow_days      INTEGER NOT NULL DEFAULT 30,
    fine_per_day     NUMERIC(8,2) NOT NULL DEFAULT 0.50,
    min_credit_score INTEGER NOT NULL DEFAULT 60,
    enabled          INTEGER NOT NULL DEFAULT 1,
    update_time      TIMESTAMP DEFAULT current_timestamp,
    CHECK (max_borrow_count > 0),
    CHECK (borrow_days > 0),
    CHECK (fine_per_day >= 0),
    CHECK (min_credit_score >= 0 AND min_credit_score <= 120),
    CHECK (enabled IN (0, 1))
);

COMMENT ON TABLE borrow_rule IS '借阅规则配置表';
COMMENT ON COLUMN borrow_rule.reader_type IS '读者类型：老师/学生';
COMMENT ON COLUMN borrow_rule.max_borrow_count IS '最大可借数量';
COMMENT ON COLUMN borrow_rule.borrow_days IS '借阅天数';
COMMENT ON COLUMN borrow_rule.fine_per_day IS '每日逾期罚金';
COMMENT ON COLUMN borrow_rule.min_credit_score IS '允许借阅/预约的最低信用分';

INSERT INTO borrow_rule (reader_type, max_borrow_count, borrow_days, fine_per_day, min_credit_score, enabled)
SELECT '老师', 10, 60, 0.50, 60, 1
WHERE NOT EXISTS (SELECT 1 FROM borrow_rule WHERE reader_type = '老师');

INSERT INTO borrow_rule (reader_type, max_borrow_count, borrow_days, fine_per_day, min_credit_score, enabled)
SELECT '学生', 5, 30, 0.50, 60, 1
WHERE NOT EXISTS (SELECT 1 FROM borrow_rule WHERE reader_type = '学生');

INSERT INTO sys_permission (perm_code, perm_name)
SELECT 'borrow_rule:manage', '借阅规则配置'
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code = 'borrow_rule:manage');

INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 1, perm_id
FROM sys_permission
WHERE perm_code = 'borrow_rule:manage'
  AND NOT EXISTS (
      SELECT 1 FROM sys_role_permission rp
      WHERE rp.role_id = 1 AND rp.perm_id = sys_permission.perm_id
  );
