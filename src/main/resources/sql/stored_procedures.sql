-- =========================================
-- LibrarySystem 存储过程脚本（模块 1.5）
--
-- 包含：
--   sp_process_expired_reservations — 超时未取预约自动取消并顺延
--   sp_confirm_pickup           — 馆员确认读者到馆取书
-- =========================================

SET client_encoding = 'UTF8';

-- =========================================
-- 初始化现有读者的信用分记录
-- =========================================
INSERT INTO reader_credit (reader_id, credit_score, total_borrowed, total_returned, total_fined, credit_level)
SELECT reader_id, 100, 0, 0, 0, '正常'
FROM reader_info ri
WHERE NOT EXISTS (SELECT 1 FROM reader_credit rc WHERE rc.reader_id = ri.reader_id);


-- =========================================
-- 1. sp_process_expired_reservations
--    清理超时未取预约：查找所有已锁定超过48小时
--    的预约记录，自动取消并顺延给下一位排队者。
--
-- 用法: SELECT * FROM sp_process_expired_reservations();
-- =========================================
CREATE OR REPLACE FUNCTION sp_process_expired_reservations()
    RETURNS TABLE(
        canceled_resv_id  BIGINT,
        reader_name       VARCHAR(32),
        book_name         VARCHAR(100),
        next_reader_name  VARCHAR(32)
    )
    LANGUAGE plpgsql
AS $$
DECLARE
    r               RECORD;
    v_book_name     VARCHAR(100);
    v_next_resv_id  BIGINT;
    v_next_reader   BIGINT;
    v_next_name     VARCHAR(32);
BEGIN
    FOR r IN
        SELECT br.resv_id, br.reader_id, br.book_id, ri.name AS rname
        FROM book_reservation br
                 JOIN reader_info ri ON br.reader_id = ri.reader_id
        WHERE br.status = '已锁定'
          AND br.lock_expire < NOW()
    LOOP
        -- 获取图书名称
        SELECT name INTO v_book_name FROM book_info WHERE book_id = r.book_id;

        -- 取消当前预约
        UPDATE book_reservation
        SET status = '已过期'
        WHERE resv_id = r.resv_id;

        -- 通知当前预约者预约已过期
        INSERT INTO message_box (reader_id, title, content, msg_type)
        VALUES (
                   r.reader_id,
                   '预约已过期',
                   '您预约的《' || COALESCE(v_book_name, '图书') || '》到馆通知已超过 48 小时未取书，预约已自动取消。如有需要请重新预约。',
                   'SYSTEM_NOTICE'
               );

        -- 顺延给下一位排队者
        SELECT resv_id, reader_id INTO v_next_resv_id, v_next_reader
        FROM book_reservation
        WHERE book_id = r.book_id AND status = '排队中'
        ORDER BY resv_date ASC
        LIMIT 1;

        IF FOUND THEN
            -- 锁定下一位
            UPDATE book_reservation
            SET status = '已锁定',
                lock_expire = current_timestamp + INTERVAL '48 hours'
            WHERE resv_id = v_next_resv_id;

            -- 通知下一位
            SELECT name INTO v_next_name FROM reader_info WHERE reader_id = v_next_reader;
            INSERT INTO message_box (reader_id, title, content, msg_type)
            VALUES (
                       v_next_reader,
                       '预约图书已到馆',
                       '您预约的《' || COALESCE(v_book_name, '图书') || '》已可到馆办理借阅，请在 48 小时内到馆取书。',
                       'PICKUP_NOTICE'
                   );
        END IF;

        -- 输出
        canceled_resv_id := r.resv_id;
        reader_name      := r.rname;
        book_name        := v_book_name;
        next_reader_name := COALESCE(v_next_name, '无（排队队列已空）');
        RETURN NEXT;
    END LOOP;

    RETURN;
END;
$$;

COMMENT ON FUNCTION sp_process_expired_reservations() IS
    '清理超时未取预约：取消已锁定超过48h的预约 → 通知当前预约者 → 顺延给下一位排队者';


-- =========================================
-- 3. sp_confirm_pickup
--    馆员确认读者到馆取书：将预约状态改为"已完成"，
--    并为该读者自动创建借阅记录。
--
-- 用法: SELECT * FROM sp_confirm_pickup(1);
--       参数: 预约编号
--       返回: (success, message)
-- =========================================
CREATE OR REPLACE FUNCTION sp_confirm_pickup(p_resv_id BIGINT)
    RETURNS TABLE(success BOOLEAN, message TEXT)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_book_id    BIGINT;
    v_reader_id  BIGINT;
    v_status     VARCHAR(16);
    v_book_name  VARCHAR(100);
BEGIN
    -- 查询预约信息
    SELECT br.book_id, br.reader_id, br.status, bi.name
    INTO v_book_id, v_reader_id, v_status, v_book_name
    FROM book_reservation br
             JOIN book_info bi ON br.book_id = bi.book_id
    WHERE br.resv_id = p_resv_id;

    IF NOT FOUND THEN
        success := false;
        message := '预约记录不存在';
        RETURN NEXT;
        RETURN;
    END IF;

    IF v_status != '已锁定' THEN
        success := false;
        message := '预约状态不是"已锁定"，当前状态: ' || COALESCE(v_status, '未知');
        RETURN NEXT;
        RETURN;
    END IF;

    -- 更新预约状态
    UPDATE book_reservation
    SET status = '已完成'
    WHERE resv_id = p_resv_id;

    -- 创建借阅记录（借给该读者，借期从当前开始）
    INSERT INTO lend_list (book_id, reader_id, lend_date, back_date)
    VALUES (v_book_id, v_reader_id, current_timestamp, NULL);

    -- 通知读者
    INSERT INTO message_box (reader_id, title, content, msg_type)
    VALUES (
               v_reader_id,
               '取书成功',
               '您已成功借阅《' || COALESCE(v_book_name, '图书') || '》，请在 30 天内归还。',
               'SYSTEM_NOTICE'
           );

    success := true;
    message := '取书成功，已创建借阅记录';
    RETURN NEXT;
END;
$$;

COMMENT ON FUNCTION sp_confirm_pickup(BIGINT) IS
    '馆员确认预约取书：预约 → 已完成 + 创建借阅记录 + 发送通知';
