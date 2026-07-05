/**
 * 作用：注册资格 DAO 接口，声明资格校验、名单维护和批量入库操作。
 */
package com.library.dao;

import com.library.bean.RegisterQualification;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.stereotype.Repository;

import javax.annotation.Resource;
import java.util.List;

@Repository
public class RegisterQualificationDao {

    @Resource
    private SqlSessionTemplate sqlSessionTemplate;

    private final static String NAMESPACE = "com.library.dao.RegisterQualificationDao.";

    /**
     * 查询全部注册资格记录。
     */
    public List<RegisterQualification> getAllQualifications() {
        return sqlSessionTemplate.selectList(NAMESPACE + "getAllQualifications");
    }

    /**
     * 根据姓名和学工号查询注册资格。
     */
    public RegisterQualification findByNameAndReaderNo(String name, String readerNo) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "findByNameAndReaderNo",
            new java.util.HashMap<String, String>() {{
                put("name", name);
                put("readerNo", readerNo);
            }});
    }

    /**
     * 插入一条注册资格记录。
     */
    public int addQualification(RegisterQualification qualification) {
        return sqlSessionTemplate.insert(NAMESPACE + "addQualification", qualification);
    }

    /**
     * 根据资格编号删除注册资格记录。
     */
    public int deleteQualification(long id) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteQualification", id);
    }

    /**
     * 根据资格编号更新注册资格状态。
     */
    public int updateStatus(long id, int status) {
        java.util.HashMap<String, Object> map = new java.util.HashMap<>();
        map.put("id", id);
        map.put("status", status);
        return sqlSessionTemplate.update(NAMESPACE + "updateStatus", map);
    }

    /**
     * 根据资格编号查询注册资格详情。
     */
    public RegisterQualification getQualification(long id) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getQualification", id);
    }
}
