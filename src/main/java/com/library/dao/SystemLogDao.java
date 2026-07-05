/**
 * 作用：系统日志数据访问层（MyBatis SqlSessionTemplate 风格，参考 CreditDao）
 */
package com.library.dao;

import com.library.bean.SystemLog;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class SystemLogDao {

    private static final String NAMESPACE = "com.library.dao.SystemLogDao.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    /**
     * 插入一条日志
     */
    public int insertLog(SystemLog log) {
        return sqlSessionTemplate.insert(NAMESPACE + "insertLog", log);
    }

    /**
     * 按条件分页查询日志
     * <p>params 期望字段: logType / keyword / startDate / endDate / offset / pageSize</p>
     */
    public List<SystemLog> searchLogs(Map<String, Object> params) {
        return sqlSessionTemplate.selectList(NAMESPACE + "searchLogs", params);
    }

    /**
     * 按条件统计总数（同 searchLogs 条件，过滤掉 offset/pageSize）
     */
    public int countLogs(Map<String, Object> params) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "countLogs", params);
    }
}
