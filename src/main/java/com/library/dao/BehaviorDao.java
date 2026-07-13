/**
 * 作用：读者行为记录与分析数据访问层。
 */
package com.library.dao;

import com.library.bean.UserBehavior;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class BehaviorDao {
    private static final String NAMESPACE = "com.library.dao.InteractionMapper.";

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    public int add(UserBehavior behavior) {
        return sqlSessionTemplate.insert(NAMESPACE + "addBehavior", behavior);
    }

    public List<Map<String, Object>> summarizeByType(Long readerId) {
        return sqlSessionTemplate.selectList(NAMESPACE + "summarizeBehaviorByType", readerId);
    }

    public List<Map<String, Object>> listTopReaders(int limit) {
        return sqlSessionTemplate.selectList(NAMESPACE + "listTopBehaviorReaders", limit);
    }

    public List<UserBehavior> listRecent(Long readerId, int limit) {
        Map<String, Object> params = new HashMap<>();
        params.put("readerId", readerId);
        params.put("limit", limit);
        return sqlSessionTemplate.selectList(NAMESPACE + "listRecentBehaviors", params);
    }
}
