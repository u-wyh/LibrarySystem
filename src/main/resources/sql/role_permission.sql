-- =========================================
-- LibrarySystem 模块2：角色权限表（2.1, 2.2）
-- 细粒度多角色权限控制
-- =========================================

SET client_encoding = 'UTF8';

-- =========================================
-- 2.1 角色表 sys_role
-- 定义系统角色：系统管理员、馆员、教师、学生
-- =========================================
CREATE TABLE IF NOT EXISTS sys_role (
    role_id    SERIAL PRIMARY KEY,
    role_name  VARCHAR(32) NOT NULL UNIQUE,
    role_desc  VARCHAR(128)
);

ALTER TABLE sys_role DROP CONSTRAINT IF EXISTS sys_role_role_name_check;

COMMENT ON TABLE sys_role IS '系统角色表';
COMMENT ON COLUMN sys_role.role_name IS '角色名称：内置角色使用 SYSTEM_ADMIN/LIBRARIAN/TEACHER/STUDENT，也允许管理员新增自定义角色';

-- =========================================
-- 2.1 权限表 sys_permission
-- 定义系统权限码
-- =========================================
CREATE TABLE IF NOT EXISTS sys_permission (
    perm_id    SERIAL PRIMARY KEY,
    perm_code  VARCHAR(64) NOT NULL UNIQUE,
    perm_name  VARCHAR(64)
);

COMMENT ON TABLE sys_permission IS '系统权限表';
COMMENT ON COLUMN sys_permission.perm_code IS '权限码格式：资源:操作，如 book:create, book:delete';

-- =========================================
-- 2.1 角色权限关联表 sys_role_permission
-- 多对多关联角色与权限
-- =========================================
CREATE TABLE IF NOT EXISTS sys_role_permission (
    role_id INTEGER REFERENCES sys_role(role_id) ON DELETE CASCADE,
    perm_id INTEGER REFERENCES sys_permission(perm_id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, perm_id)
);

COMMENT ON TABLE sys_role_permission IS '角色权限关联表';

-- =========================================
-- 2.2 扩展 admin 表，增加 role_id
-- =========================================
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'admin' AND column_name = 'role_id'
    ) THEN
        ALTER TABLE admin ADD COLUMN role_id INTEGER DEFAULT 1;
    END IF;
END
$$;

-- =========================================
-- 2.2 新增 librarian 表
-- =========================================
CREATE TABLE IF NOT EXISTS librarian (
    lib_id      BIGSERIAL PRIMARY KEY,
    name        VARCHAR(32) NOT NULL,
    employee_no VARCHAR(16) NOT NULL UNIQUE,
    password    VARCHAR(32) NOT NULL,
    role_id     INTEGER DEFAULT 2 REFERENCES sys_role(role_id),
    phone       VARCHAR(16),
    email       VARCHAR(64),
    status      INTEGER DEFAULT 1
                CHECK (status IN (0, 1)),
    create_time TIMESTAMP DEFAULT current_timestamp
);

COMMENT ON TABLE librarian IS '馆员表';
COMMENT ON COLUMN librarian.employee_no IS '工号（8位数字）';
COMMENT ON COLUMN librarian.status IS '状态：0-禁用 1-启用';

-- =========================================
-- 2.2 扩展 reader_info 表，增加 role_id
-- =========================================
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'reader_info' AND column_name = 'role_id'
    ) THEN
        ALTER TABLE reader_info ADD COLUMN role_id INTEGER DEFAULT 4;
    END IF;
END
$$;

COMMENT ON COLUMN reader_info.role_id IS '读者角色：3-教师 / 4-学生';

-- =========================================
-- 初始化角色数据
-- =========================================
INSERT INTO sys_role (role_id, role_name, role_desc)
SELECT v.role_id, v.role_name, v.role_desc
FROM (
    SELECT 1 AS role_id, 'SYSTEM_ADMIN' AS role_name, '系统管理员，拥有全部权限' AS role_desc UNION ALL
    SELECT 2, 'LIBRARIAN', '馆员，负责图书管理和读者服务' UNION ALL
    SELECT 3, 'TEACHER', '教师读者' UNION ALL
    SELECT 4, 'STUDENT', '学生读者'
) v
WHERE NOT EXISTS (
    SELECT 1 FROM sys_role r WHERE r.role_id = v.role_id OR r.role_name = v.role_name
);

SELECT setval('sys_role_role_id_seq', (SELECT GREATEST(COALESCE(MAX(role_id), 1), 1) FROM sys_role));

-- =========================================
-- 初始化权限数据
-- =========================================
INSERT INTO sys_permission (perm_code, perm_name)
SELECT v.perm_code, v.perm_name
FROM (
    -- 图书相关权限
    SELECT 'book:view' AS perm_code, '查看图书' AS perm_name UNION ALL
    SELECT 'book:create', '新增图书' UNION ALL
    SELECT 'book:edit', '编辑图书' UNION ALL
    SELECT 'book:delete', '删除图书' UNION ALL
    SELECT 'book:import', '批量导入图书' UNION ALL
    -- 读者相关权限
    SELECT 'reader:manage', '读者管理' UNION ALL
    SELECT 'reader:view_all', '查看全部读者' UNION ALL
    SELECT 'reader:view_self', '查看个人资料' UNION ALL
    SELECT 'reader:edit_self', '编辑个人资料' UNION ALL
    -- 借阅相关权限
    SELECT 'lend:create', '办理借书' UNION ALL
    SELECT 'lend:return', '办理还书' UNION ALL
    SELECT 'lend:view_all', '查看全部借阅记录' UNION ALL
    SELECT 'lend:view_self', '查看个人借阅记录' UNION ALL
    SELECT 'lend:approve_reserve', '审核预约' UNION ALL
    -- 预约相关权限
    SELECT 'reserve:create', '预约图书' UNION ALL
    SELECT 'reserve:view_self', '查看个人预约' UNION ALL
    SELECT 'reserve:manage', '管理预约' UNION ALL
    -- 罚金相关权限
    SELECT 'fine:process', '处理罚金' UNION ALL
    SELECT 'fine:view_self', '查看个人罚金' UNION ALL
    -- 报告相关权限
    SELECT 'report:view_all', '查看全部报告' UNION ALL
    SELECT 'report:view_self', '查看个人报告' UNION ALL
    -- 荐购相关权限
    SELECT 'purchase:create', '提交图书荐购' UNION ALL
    SELECT 'purchase:approve', '审核荐购' UNION ALL
    -- 消息相关权限
    SELECT 'message:view', '查看消息' UNION ALL
    -- 公告相关权限
    SELECT 'announcement:manage', '管理公告' UNION ALL
    SELECT 'announcement:view', '查看公告' UNION ALL
    -- 图书互动相关权限
    SELECT 'favorite:use', '收藏图书' UNION ALL
    SELECT 'review:create', '发表评论和评分' UNION ALL
    SELECT 'review:manage', '管理图书评论' UNION ALL
    SELECT 'rank:view', '查看热门图书榜单' UNION ALL
    SELECT 'rank:manage', '查看后台热门榜单' UNION ALL
    SELECT 'behavior:view', '查看读者行为分析' UNION ALL
    SELECT 'profile:view', '查看用户兴趣画像' UNION ALL
    -- AI 相关权限
    SELECT 'ai:chat', '使用 AI 阅读助手' UNION ALL
    SELECT 'ai:search', '使用智能语义搜索' UNION ALL
    -- 信用分相关权限
    SELECT 'credit:view_self', '查看个人信用分' UNION ALL
    SELECT 'credit:manage', '管理读者信用分' UNION ALL
    SELECT 'borrow_rule:manage', '借阅规则配置' UNION ALL
    -- 通用账号权限
    SELECT 'password:change', '修改本人密码' UNION ALL
    -- 系统管理权限
    SELECT 'sys:role_manage', '角色管理' UNION ALL
    SELECT 'sys:librarian_manage', '馆员管理' UNION ALL
    SELECT 'sys:log_view', '查看日志' UNION ALL
    SELECT 'sys:backup', '数据备份'
) v
WHERE NOT EXISTS (
    SELECT 1 FROM sys_permission p WHERE p.perm_code = v.perm_code
);

-- =========================================
-- 初始化角色权限关联
-- =========================================
-- 系统管理员：全部权限
INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 1, perm_id FROM sys_permission
WHERE NOT EXISTS (
    SELECT 1 FROM sys_role_permission rp
    WHERE rp.role_id = 1 AND rp.perm_id = sys_permission.perm_id
);

-- 馆员：图书管理、读者管理（限查询）、借阅管理、预约审核、罚金处理、报告查看
INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 2, perm_id FROM sys_permission
WHERE perm_code IN (
    'book:view', 'book:create', 'book:edit', 'book:import',
    'reader:manage', 'reader:view_all',
    'lend:create', 'lend:return', 'lend:view_all',
    'lend:approve_reserve', 'reserve:manage',
    'fine:process',
    'report:view_all',
    'purchase:approve',
    'message:view',
    'announcement:manage', 'announcement:view',
    'review:manage', 'rank:manage', 'behavior:view', 'profile:view',
    'ai:chat', 'ai:search',
    'credit:manage',
    'borrow_rule:manage',
    'password:change'
)
AND NOT EXISTS (
    SELECT 1 FROM sys_role_permission rp
    WHERE rp.role_id = 2 AND rp.perm_id = sys_permission.perm_id
);

-- 教师：查看图书、预约、荐购、借阅、查看个人报告
INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 3, perm_id FROM sys_permission
WHERE perm_code IN (
    'book:view',
    'reader:view_self', 'reader:edit_self',
    'lend:create', 'lend:return', 'lend:view_self',
    'reserve:create', 'reserve:view_self',
    'report:view_self',
    'message:view', 'announcement:view',
    'purchase:create',
    'favorite:use', 'review:create', 'rank:view',
    'ai:chat', 'ai:search',
    'credit:view_self', 'fine:view_self',
    'password:change'
)
AND NOT EXISTS (
    SELECT 1 FROM sys_role_permission rp
    WHERE rp.role_id = 3 AND rp.perm_id = sys_permission.perm_id
);

-- 学生：同教师（可根据需要调整差异）
INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 4, perm_id FROM sys_permission
WHERE perm_code IN (
    'book:view',
    'reader:view_self', 'reader:edit_self',
    'lend:create', 'lend:return', 'lend:view_self',
    'reserve:create', 'reserve:view_self',
    'report:view_self',
    'message:view', 'announcement:view',
    'purchase:create',
    'favorite:use', 'review:create', 'rank:view',
    'ai:chat', 'ai:search',
    'credit:view_self', 'fine:view_self',
    'password:change'
)
AND NOT EXISTS (
    SELECT 1 FROM sys_role_permission rp
    WHERE rp.role_id = 4 AND rp.perm_id = sys_permission.perm_id
);

-- =========================================
-- 2.2 数据迁移：现有管理员设置为系统管理员角色
-- =================================--------
UPDATE admin SET role_id = 1 WHERE role_id IS NULL;

-- =========================================
-- 2.2 数据迁移：根据读者类型设置角色
-- =========================================
UPDATE reader_info SET role_id = 3 WHERE reader_type = '老师';
UPDATE reader_info SET role_id = 4 WHERE reader_type = '学生';
-- 默认设置为学生
UPDATE reader_info SET role_id = 4 WHERE role_id IS NULL;

-- =========================================
-- 初始化默认馆员账号（密码：lib123456）
-- =========================================
INSERT INTO librarian (name, employee_no, password, role_id, phone, email)
SELECT '馆员01', '20000001', MD5('lib123456'), 2, '13800000001', 'lib01@library.com'
WHERE NOT EXISTS (
    SELECT 1 FROM librarian WHERE employee_no = '20000001'
);

-- =========================================
-- 新增索引以提升查询性能
-- =========================================
CREATE INDEX IF NOT EXISTS idx_admin_role ON admin(role_id);
CREATE INDEX IF NOT EXISTS idx_reader_role ON reader_info(role_id);
CREATE INDEX IF NOT EXISTS idx_librarian_status ON librarian(status);
CREATE INDEX IF NOT EXISTS idx_role_perm_role ON sys_role_permission(role_id);
CREATE INDEX IF NOT EXISTS idx_role_perm_perm ON sys_role_permission(perm_id);
