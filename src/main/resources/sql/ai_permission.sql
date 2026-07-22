-- 作用：为已有数据库补齐 AI 阅读助手权限，避免 AJAX 请求被权限拦截成 403 页面。

CREATE TABLE IF NOT EXISTS book_embedding (
    book_id BIGINT PRIMARY KEY,
    embedding TEXT NOT NULL,
    updated_at TIMESTAMP DEFAULT current_timestamp
);

COMMENT ON TABLE book_embedding IS 'AI 语义搜索图书向量表';
COMMENT ON COLUMN book_embedding.book_id IS '图书编号';
COMMENT ON COLUMN book_embedding.embedding IS 'Embedding 向量 JSON';
COMMENT ON COLUMN book_embedding.updated_at IS '向量更新时间';

INSERT INTO sys_permission (perm_code, perm_name)
SELECT 'ai:chat', '使用 AI 阅读助手'
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code = 'ai:chat');

INSERT INTO sys_permission (perm_code, perm_name)
SELECT 'ai:search', '使用智能语义搜索'
WHERE NOT EXISTS (SELECT 1 FROM sys_permission WHERE perm_code = 'ai:search');

INSERT INTO sys_role_permission (role_id, perm_id)
SELECT r.role_id, p.perm_id
FROM sys_role r
CROSS JOIN sys_permission p
WHERE r.role_id IN (1, 2, 3, 4)
  AND p.perm_code IN ('ai:chat', 'ai:search')
  AND NOT EXISTS (
      SELECT 1 FROM sys_role_permission rp
      WHERE rp.role_id = r.role_id AND rp.perm_id = p.perm_id
  );
