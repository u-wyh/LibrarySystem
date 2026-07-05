/**
 * 作用：存储过程 DAO，封装对数据库存储过程的调用，
 *      用于过期预约清理和预约取书确认。
 */
package com.library.dao;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.List;
import java.util.Map;

@Repository
public class ProcedureDao {

    private static final String NAMESPACE = "com.library.dao.ProcedureDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    /**
     * 调用 sp_process_expired_reservations 清理超时未取预约。
     *
     * @return 处理结果列表，每项包含 canceled_resv_id, reader_name, book_name, next_reader_name
     */
    public List<Map<String, Object>> processExpiredReservations() {
        return sqlSessionTemplate.selectList(NAMESPACE + "processExpiredReservations");
    }

    /**
     * 调用 sp_confirm_pickup 确认读者到馆取书。
     *
     * @param resvId 预约编号
     * @return 包含 success(boolean) 和 message(String) 的 Map
     */
    public Map<String, Object> confirmPickup(long resvId) {
        Map<String, Object> params = new java.util.HashMap<>();
        params.put("resvId", resvId);
        List<Map<String, Object>> result = sqlSessionTemplate.selectList(NAMESPACE + "confirmPickup", params);
        return result.isEmpty() ? null : result.get(0);
    }
}
