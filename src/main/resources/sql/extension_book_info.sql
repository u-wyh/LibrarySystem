-- =========================================
-- LibrarySystem book_info 扩展字段迁移（模块 1.2）
-- =========================================

SET client_encoding = 'UTF8';

-- 1. 添加扩展字段
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'book_info' AND column_name = 'status') THEN
        ALTER TABLE book_info ADD COLUMN status VARCHAR(16) DEFAULT '在馆';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'book_info' AND column_name = 'location') THEN
        ALTER TABLE book_info ADD COLUMN location VARCHAR(64);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'book_info' AND column_name = 'shelf_no') THEN
        ALTER TABLE book_info ADD COLUMN shelf_no VARCHAR(32);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'book_info' AND column_name = 'total_stock') THEN
        ALTER TABLE book_info ADD COLUMN total_stock INTEGER DEFAULT 0;
    END IF;
END
$$;

COMMENT ON COLUMN book_info.status      IS '图书状态：在馆/借出/全部借出/破损/遗失';
COMMENT ON COLUMN book_info.location   IS '馆藏位置（如 A区-3楼-文学区）';
COMMENT ON COLUMN book_info.shelf_no   IS '书架编号';
COMMENT ON COLUMN book_info.total_stock IS '总库存（供参考，可借数量用 number 字段）';

-- 2. 迁移现有数据
--    total_stock 初始化为当前 number 值（现有数据中 number 就是最初入库总量）
--    status 根据 number 是否 = 0 判定
UPDATE book_info
SET total_stock = number,
    status      = CASE WHEN number <= 0 THEN '全部借出' ELSE '在馆' END,
    location    = CASE
                      WHEN class_id <= 5  THEN 'A区-1楼-社科区'
                      WHEN class_id <= 10 THEN 'A区-2楼-人文区'
                      WHEN class_id <= 15 THEN 'B区-1楼-科技区'
                      WHEN class_id <= 18 THEN 'B区-2楼-工业技术区'
                      ELSE 'C区-1楼-综合区'
                  END,
    shelf_no    = 'SH-' || LPAD(book_id::TEXT, 4, '0')
WHERE total_stock IS NULL OR total_stock = 0;
