-- =========================================
-- LibrarySystem 全量迁移脚本（v2）
-- 将模块 1-4 涉及的所有 DDL 整合为一份脚本。
-- 在空数据库执行一次即可支持完整功能。
-- =========================================

SET client_encoding = 'UTF8';

-- =========================================
-- 基础表（依赖原始 library_opengauss.sql）
-- 假设：admin, class_info, book_info, reader_info, reader_card, lend_list, register_qualification 已存在。
-- =========================================

-- =========================================
-- 1.1 扩展业务表
-- =========================================
\i extension_tables.sql

-- 1.2 book_info 扩展字段
\i extension_book_info.sql

-- 1.3 触发器
\i triggers.sql

-- 1.4 / 1.5 存储过程
\i stored_procedures.sql

-- 2.1 / 2.2 角色权限表 + 数据迁移
\i role_permission.sql

-- =========================================
-- 初始化数据：角色、权限、关联
-- =========================================
INSERT INTO sys_role(role_id, role_name, role_desc) VALUES
    (1, 'SYSTEM_ADMIN', '系统管理员：拥有所有权限'),
    (2, 'LIBRARIAN', '馆员：负责日常借还、预约、罚金、盘点'),
    (3, 'TEACHER', '教师：享有更高借阅权限'),
    (4, 'STUDENT', '学生：基础借阅权限')
ON CONFLICT (role_id) DO NOTHING;

-- 重置序列
SELECT setval('sys_role_role_id_seq', (SELECT MAX(role_id) FROM sys_role));

INSERT INTO sys_permission(perm_id, perm_code, perm_name) VALUES
    (1, 'book:view', '查看图书'),
    (2, 'book:create', '新增图书'),
    (3, 'book:edit', '编辑图书'),
    (4, 'book:delete', '删除图书'),
    (5, 'reader:manage', '管理读者'),
    (6, 'lend:create', '办理借书'),
    (7, 'lend:return', '办理还书'),
    (8, 'lend:approve_reserve', '审核预约'),
    (9, 'fine:process', '处理罚金'),
    (10, 'report:view_all', '查看全馆报表'),
    (11, 'report:view_self', '查看个人报表'),
    (12, 'purchase:approve', '审核荐购'),
    (13, 'purchase:suggest', '提交荐购'),
    (14, 'reservation:create', '发起预约'),
    (15, 'credit:view', '查看信用分'),
    (16, 'credit:deduct', '手动扣分')
ON CONFLICT (perm_id) DO NOTHING;

SELECT setval('sys_permission_perm_id_seq', (SELECT MAX(perm_id) FROM sys_permission));

-- 角色-权限映射
INSERT INTO sys_role_permission(role_id, perm_id) VALUES
    -- 系统管理员：全部
    (1, 1),(1, 2),(1, 3),(1, 4),(1, 5),(1, 6),(1, 7),(1, 8),(1, 9),(1, 10),(1, 11),(1, 12),(1, 13),(1, 14),(1, 15),(1, 16),
    -- 馆员
    (2, 1),(2, 2),(2, 3),(2, 5),(2, 6),(2, 7),(2, 8),(2, 9),(2, 11),(2, 12),(2, 14),(2, 15),(2, 16),
    -- 教师
    (3, 1),(3, 11),(3, 13),(3, 14),(3, 15),
    -- 学生
    (4, 1),(4, 11),(4, 13),(4, 14),(4, 15)
ON CONFLICT (role_id, perm_id) DO NOTHING;

-- =========================================
-- 现有多角色数据迁移
-- =========================================
UPDATE admin SET role_id = 1 WHERE role_id IS NULL;
UPDATE reader_info SET role_id = CASE
    WHEN reader_type = '老师' THEN 3
    WHEN reader_type = '学生' THEN 4
    ELSE 4
END WHERE role_id IS NULL;

-- =========================================
-- 系统日志表
-- =========================================
\i system_log.sql
