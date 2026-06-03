-- =========================================
-- LibrarySystem 存储过程脚本（模块 1.4 + 1.5）
--
-- 包含：
--   sp_calculate_overdue_fines  — 批量逾期审查、罚款、扣信用分、发催还通知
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
-- 1. sp_calculate_overdue_fines
--    批量逾期审查：扫描超期未还图书，计算滞纳金、
--    写入罚单、扣减信用分、发送催还通知。
--
-- 用法: SELECT * FROM sp_calculate_overdue_fines(NULL, NULL);
--       SELECT * FROM sp_calculate_overdue_fines('2026-01-01', '2026-06-01');
-- =========================================
CREATE OR REPLACE FUNCTION sp_calculate_overdue_fines(
    p_start_date DATE DEFAULT NULL,
    p_end_date DATE DEFAULT NULL
)
    RETURNS TABLE(
        reader_id_out     BIGINT,
        reader_name_out   VARCHAR(32),
        book_name_out     VARCHAR(100),
        overdue_days_out  INTEGER,
        fine_amount_out   NUMERIC(10,2),
        credit_deduct_out INTEGER
    )
    LANGUAGE plpgsql
AS $$
DECLARE
    r                RECORD;
    v_overdue_days   INTEGER;
    v_fine_amount    NUMERIC(10,2);
    v_credit_deduct  INTEGER;
    v_current_score  INTEGER;
BEGIN
    FOR r IN
        SELECT l.ser_num, l.reader_id, l.book_id, l.lend_date,
               ri.name AS reader_name, bi.name AS book_name
        FROM lend_list l
                 JOIN reader_info ri ON l.reader_id = ri.reader_id
                 JOIN book_info bi ON l.book_id = bi.book_id
        WHERE l.back_date IS NULL
          AND l.lend_date + INTERVAL '30 days' < NOW()
          AND (p_start_date IS NULL OR l.lend_date >= p_start_date::TIMESTAMP)
          AND (p_end_date IS NULL   OR l.lend_date <= p_end_date::TIMESTAMP)
          AND NOT EXISTS (
            SELECT 1 FROM fine_record fr WHERE fr.lend_ser_num = l.ser_num
        )
    LOOP
        -- 计算逾期天数（从第31天开始计）和滞纳金 0.5 元/天
        v_overdue_days  := EXTRACT(DAY FROM (NOW() - r.lend_date - INTERVAL '30 days'));
        v_fine_amount   := GREATEST(0, ROUND(v_overdue_days::NUMERIC * 0.5, 2));
        v_credit_deduct := GREATEST(5, FLOOR(v_fine_amount / 10)::INTEGER);

        -- 写入罚单（跳过已存在的）
        INSERT INTO fine_record (reader_id, lend_ser_num, fine_amount, fine_reason, paid_status)
        VALUES (r.reader_id, r.ser_num, v_fine_amount,
                '逾期 ' || v_overdue_days || ' 天滞纳金', 0);

        -- 扣减信用分，自动更新信用等级
        SELECT COALESCE(credit_score, 100) INTO v_current_score
        FROM reader_credit WHERE reader_id = r.reader_id;

        IF NOT FOUND THEN
            INSERT INTO reader_credit (reader_id, credit_score, total_fined, credit_level)
            VALUES (r.reader_id, 100 - v_credit_deduct, v_fine_amount,
                    CASE WHEN (100 - v_credit_deduct) < 60 THEN '冻结' ELSE '正常' END);
        ELSE
            v_current_score := GREATEST(0, v_current_score - v_credit_deduct);
            UPDATE reader_credit
            SET credit_score = v_current_score,
                total_fined  = total_fined + v_fine_amount,
                credit_level = CASE WHEN v_current_score < 60 THEN '冻结' ELSE '正常' END,
                update_time  = NOW()
            WHERE reader_id = r.reader_id;
        END IF;

        -- 发送催还通知 (1.5 消息联动)
        INSERT INTO message_box (reader_id, title, content, msg_type)
        VALUES (
                   r.reader_id,
                   '逾期催还通知',
                   '您好！您借阅的《' || r.book_name || '》已逾期 ' || v_overdue_days
                       || ' 天，产生滞纳金 ' || v_fine_amount || ' 元，信用分已扣除 '
                       || v_credit_deduct || ' 分。请尽快归还图书，以免影响借阅权限。',
                   'OVERDUE_REMIND'
               );

        -- 输出结果行
        reader_id_out     := r.reader_id;
        reader_name_out   := r.reader_name;
        book_name_out     := r.book_name;
        overdue_days_out  := v_overdue_days;
        fine_amount_out   := v_fine_amount;
        credit_deduct_out := v_credit_deduct;
        RETURN NEXT;
    END LOOP;

    -- 若无逾期记录，返回空集
    RETURN;
END;
$$;

COMMENT ON FUNCTION sp_calculate_overdue_fines(DATE, DATE) IS
    '批量逾期审查：扫描超期未还图书 → 计算滞纳金 → 写入罚单 → 扣信用分 → 发送催还通知';


-- =========================================
-- 2. sp_process_expired_reservations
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
          AND br.expire_date < NOW()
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
                expire_date = current_timestamp + INTERVAL '48 hours'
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
