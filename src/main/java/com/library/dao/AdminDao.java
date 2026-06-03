/**
 * 作用：管理员 DAO 接口，声明管理员账号查询与密码更新等数据库访问操作。
 */
package com.library.dao;

import com.library.bean.Admin;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.Map;

@Repository
public class AdminDao {

    private final static String NAMESPACE = "com.library.dao.AdminDao.";
    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    /**
     * 统计管理员账号密码匹配数量。
     */
    public int getMatchCount(final long admin_id, final String password) {
        Map<String, Object> paramMap = new HashMap<>();
        paramMap.put("admin_id", admin_id);
        paramMap.put("password", password);
        return sqlSessionTemplate.selectOne(NAMESPACE + "getMatchCount", paramMap);
    }

    /**
     * 根据管理员编号更新密码。
     */
    public int resetPassword(final long admin_id, final String password) {
        Map<String, Object> paramMap = new HashMap<>();
        paramMap.put("admin_id", admin_id);
        paramMap.put("password", password);
        return sqlSessionTemplate.update(NAMESPACE + "resetPassword", paramMap);
    }

    /**
     * 根据管理员编号查询密码。
     */
    public String getPassword(final long admin_id) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getPassword", admin_id);
    }

    /**
     * 根据管理员编号查询用户名。
     */
    public String getUsername(final long admin_id) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getUsername", admin_id);
    }

    /**
     * 根据管理员编号获取管理员信息（包含角色）
     */
    public Admin getAdminById(final long admin_id) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getAdminById", admin_id);
    }

    /**
     * 更新管理员角色
     */
    public int updateAdminRole(final long admin_id, final Integer roleId) {
        Map<String, Object> paramMap = new HashMap<>();
        paramMap.put("admin_id", admin_id);
        paramMap.put("roleId", roleId);
        return sqlSessionTemplate.update(NAMESPACE + "updateAdminRole", paramMap);
    }

}
