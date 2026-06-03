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
               CHECK (role_name IN ('SYSTEM_ADMIN', 'LIBRARIAN', 'TEACHER', 'STUDENT')),
    role_desc  VARCHAR(128)
);

COMMENT ON TABLE sys_role IS '系统角色表';
COMMENT ON COLUMN sys_role.role_name IS '角色名称：SYSTEM_ADMIN-系统管理员 / LIBRARIAN-馆员 / TEACHER-教师 / STUDENT-学生';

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
ALTER TABLE admin ADD COLUMN IF NOT EXISTS role_id INTEGER DEFAULT 1 REFERENCES sys_role(role_id);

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
ALTER TABLE reader_info ADD COLUMN IF NOT EXISTS role_id INTEGER DEFAULT 4 REFERENCES sys_role(role_id);

COMMENT ON COLUMN reader_info.role_id IS '读者角色：3-教师 / 4-学生';

-- =========================================
-- 初始化角色数据
-- =========================================
INSERT INTO sys_role (role_id, role_name, role_desc) VALUES
    (1, 'SYSTEM_ADMIN', '系统管理员，拥有全部权限'),
    (2, 'LIBRARIAN', '馆员，负责图书管理和读者服务'),
    (3, 'TEACHER', '教师读者'),
    (4, 'STUDENT', '学生读者')
ON CONFLICT (role_id) DO NOTHING;

-- =========================================
-- 初始化权限数据
-- =========================================
INSERT INTO sys_permission (perm_code, perm_name) VALUES
    -- 图书相关权限
    ('book:view', '查看图书'),
    ('book:create', '新增图书'),
    ('book:edit', '编辑图书'),
    ('book:delete', '删除图书'),
    ('book:import', '批量导入图书'),
    -- 读者相关权限
    ('reader:manage', '读者管理'),
    ('reader:view_all', '查看全部读者'),
    ('reader:view_self', '查看个人资料'),
    ('reader:edit_self', '编辑个人资料'),
    -- 借阅相关权限
    ('lend:create', '办理借书'),
    ('lend:return', '办理还书'),
    ('lend:view_all', '查看全部借阅记录'),
    ('lend:view_self', '查看个人借阅记录'),
    ('lend:approve_reserve', '审核预约'),
    -- 预约相关权限
    ('reserve:create', '预约图书'),
    ('reserve:view_self', '查看个人预约'),
    ('reserve:manage', '管理预约'),
    -- 罚金相关权限
    ('fine:process', '处理罚金'),
    ('fine:view_self', '查看个人罚金'),
    -- 报告相关权限
    ('report:view_all', '查看全部报告'),
    ('report:view_self', '查看个人报告'),
    -- 荐购相关权限
    ('purchase:suggest', '提交荐购'),
    ('purchase:approve', '审核荐购'),
    -- 消息相关权限
    ('message:view', '查看消息'),
    -- 信用分相关权限
    ('credit:view_self', '查看个人信用分'),
    -- 系统管理权限
    ('sys:role_manage', '角色管理'),
    ('sys:librarian_manage', '馆员管理'),
    ('sys:log_view', '查看日志'),
    ('sys:backup', '数据备份')
ON CONFLICT (perm_code) DO NOTHING;

-- =========================================
-- 初始化角色权限关联
-- =========================================
-- 系统管理员：全部权限
INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 1, perm_id FROM sys_permission
ON CONFLICT (role_id, perm_id) DO NOTHING;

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
    'message:view'
)
ON CONFLICT (role_id, perm_id) DO NOTHING;

-- 教师：查看图书、预约、荐购、借阅、查看个人报告
INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 3, perm_id FROM sys_permission
WHERE perm_code IN (
    'book:view',
    'reader:view_self', 'reader:edit_self',
    'lend:create', 'lend:return', 'lend:view_self',
    'reserve:create', 'reserve:view_self',
    'purchase:suggest',
    'report:view_self',
    'message:view',
    'credit:view_self', 'fine:view_self'
)
ON CONFLICT (role_id, perm_id) DO NOTHING;

-- 学生：同教师（可根据需要调整差异）
INSERT INTO sys_role_permission (role_id, perm_id)
SELECT 4, perm_id FROM sys_permission
WHERE perm_code IN (
    'book:view',
    'reader:view_self', 'reader:edit_self',
    'lend:create', 'lend:return', 'lend:view_self',
    'reserve:create', 'reserve:view_self',
    'purchase:suggest',
    'report:view_self',
    'message:view',
    'credit:view_self', 'fine:view_self'
)
ON CONFLICT (role_id, perm_id) DO NOTHING;

-- =========================================
-- 2.2 数据迁移：现有管理员设置为系统管理员角色
-- =================================--------
UPDATE admin SET role_id = 1 WHERE role_id IS NULL;

-- =========================================
-- 2.2 数据迁移：根据读者类型设置角色
-- =========================================
UPDATE reader_info SET role_id = 3 WHERE reader_type = '老师' AND role_id IS NULL;
UPDATE reader_info SET role_id = 4 WHERE reader_type = '学生' AND role_id IS NULL;
-- 默认设置为学生
UPDATE reader_info SET role_id = 4 WHERE role_id IS NULL;

-- =========================================
-- 初始化默认馆员账号（密码：lib123456）
-- =========================================
INSERT INTO librarian (name, employee_no, password, role_id, phone, email)
VALUES ('馆员01', '20000001', MD5('lib123456'), 2, '13800000001', 'lib01@library.com')
ON CONFLICT (employee_no) DO NOTHING;

-- =========================================
-- 新增索引以提升查询性能
-- =========================================
CREATE INDEX IF NOT EXISTS idx_admin_role ON admin(role_id);
CREATE INDEX IF NOT EXISTS idx_reader_role ON reader_info(role_id);
CREATE INDEX IF NOT EXISTS idx_librarian_status ON librarian(status);
CREATE INDEX IF NOT EXISTS idx_role_perm_role ON sys_role_permission(role_id);
CREATE INDEX IF NOT EXISTS idx_role_perm_perm ON sys_role_permission(perm_id);