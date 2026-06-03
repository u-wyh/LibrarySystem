/**
 * 作用：存储过程业务服务层，为控制器提供批量逾期处理、
 *      过期预约清理和预约取书确认等操作入口。
 */
package com.library.service;

import com.library.dao.ProcedureDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;
import java.util.Map;

@Service
public class ProcedureService {

    @Autowired
    private ProcedureDao procedureDao;

    /**
     * 触发批量逾期审查。
     *
     * @param startDate 开始日期（可选）
     * @param endDate   结束日期（可选）
     * @return 处理结果列表
     */
    public List<Map<String, Object>> runOverdueFinesCheck(Date startDate, Date endDate) {
        return procedureDao.calculateOverdueFines(startDate, endDate);
    }

    /**
     * 触发过期预约清理。
     *
     * @return 处理结果列表
     */
    public List<Map<String, Object>> runExpiredReservationCleanup() {
        return procedureDao.processExpiredReservations();
    }

    /**
     * 确认读者到馆取书。
     *
     * @param resvId 预约编号
     * @return 包含 success 和 message 的结果
     */
    public Map<String, Object> confirmPickup(long resvId) {
        return procedureDao.confirmPickup(resvId);
    }
}
