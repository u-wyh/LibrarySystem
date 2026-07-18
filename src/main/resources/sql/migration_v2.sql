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

-- 公告管理
\i announcement.sql

-- 演示数据增强：图书、读者、老师、馆员账号
\i demo_data_enrichment.sql

-- 书籍推荐
\i book_recommend.sql

-- 人员B：收藏、评论评分、热门榜单数据源与行为分析
\i interaction.sql

-- 人员C：用户兴趣画像
\i user_profile.sql

-- 借阅规则配置
\i borrow_rule.sql

-- =========================================
-- 系统日志表
-- =========================================
\i system_log.sql

-- Borrow due and overdue notifications
\i notification.sql

-- 数据备份功能需要导出 opengauss 拥有的基础表。
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'library_app') THEN
        ALTER ROLE library_app SYSADMIN;
    END IF;
END $$;
