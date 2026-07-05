-- =========================================
-- LibrarySystem 触发器脚本（模块 1.3）
--
-- 触发器实现自动联动：
--   1. 借书 → 库存 -1，数量归零时状态变 "全部借出"
--   2. 还书 → 库存 +1，状态恢复 "在馆"
--   3. 还书 → 触发预约队列，锁定第一条并发送到馆通知
-- =========================================

SET client_encoding = 'UTF8';

-- =========================================
-- 1. trg_lend_insert：借书触发器
--    插入借阅记录后，自动扣减图书库存并更新状态
-- =========================================
CREATE OR REPLACE FUNCTION trg_lend_insert_func() RETURNS TRIGGER AS
$$
BEGIN
    UPDATE book_info
    SET number = number - 1,
        status = CASE WHEN (number - 1) <= 0 THEN '全部借出' ELSE '在馆' END
    WHERE book_id = NEW.book_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_lend_insert ON lend_list;
CREATE TRIGGER trg_lend_insert
    AFTER INSERT ON lend_list
    FOR EACH ROW
EXECUTE PROCEDURE trg_lend_insert_func();

COMMENT ON TRIGGER trg_lend_insert ON lend_list IS '借书触发器：插入借阅记录后自动扣减 book_info.number 并同步 status';


-- =========================================
-- 2. trg_lend_update_back：还书触发器
--    更新归还日期时，自动增加图书库存并恢复 "在馆" 状态
-- =========================================
CREATE OR REPLACE FUNCTION trg_lend_update_back_func() RETURNS TRIGGER AS
$$
BEGIN
    IF OLD.back_date IS NULL AND NEW.back_date IS NOT NULL THEN
        UPDATE book_info
        SET number = number + 1,
            status = '在馆'
        WHERE book_id = NEW.book_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_lend_update_back ON lend_list;
CREATE TRIGGER trg_lend_update_back
    AFTER UPDATE OF back_date ON lend_list
    FOR EACH ROW
EXECUTE PROCEDURE trg_lend_update_back_func();

COMMENT ON TRIGGER trg_lend_update_back ON lend_list IS '还书触发器：更新 back_date 后自动增加 book_info.number 并置 status = 在馆';


-- =========================================
-- 3. trg_reservation_status：预约联动触发器
--    图书归还时，自动将预约队列第一条改为 "已锁定"
--    并向预约读者发送到馆通知（48 小时内有效）
-- =========================================
CREATE OR REPLACE FUNCTION trg_reservation_status_func() RETURNS TRIGGER AS
$$
DECLARE
    r_resv       RECORD;
    v_book_name  VARCHAR(100);
BEGIN
    IF OLD.back_date IS NULL AND NEW.back_date IS NOT NULL THEN
        -- openGauss 的 SELECT INTO 查不到行会报错，用 FOR 循环兼容无预约的还书场景。
        FOR r_resv IN
            SELECT resv_id, reader_id
            FROM book_reservation
            WHERE book_id = NEW.book_id AND status = '排队中'
            ORDER BY resv_date ASC
            LIMIT 1
        LOOP
            -- 锁定预约（48 小时内有效）
            UPDATE book_reservation
            SET status = '已锁定',
                lock_expire = current_timestamp + INTERVAL '48 hours'
            WHERE resv_id = r_resv.resv_id;

            -- 获取图书名称用于通知
            SELECT MAX(name) INTO v_book_name FROM book_info WHERE book_id = NEW.book_id;

            -- 写入到馆通知
            INSERT INTO message_box (reader_id, title, content, msg_type)
            VALUES (
                r_resv.reader_id,
                '预约图书已到馆',
                '您预约的图书《' || COALESCE(v_book_name, '') || '》已归还到馆，请在 48 小时内到馆办理借阅手续。逾期未取预约将自动取消。',
                'PICKUP_NOTICE'
            );
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_reservation_status ON lend_list;
CREATE TRIGGER trg_reservation_status
    AFTER UPDATE OF back_date ON lend_list
    FOR EACH ROW
EXECUTE PROCEDURE trg_reservation_status_func();

COMMENT ON TRIGGER trg_reservation_status ON lend_list IS '预约联动触发器：还书后自动锁定预约队列第一条并发送到馆通知';
