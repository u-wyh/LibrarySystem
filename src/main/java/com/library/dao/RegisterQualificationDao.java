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

    public List<RegisterQualification> getAllQualifications() {
        return sqlSessionTemplate.selectList(NAMESPACE + "getAllQualifications");
    }

    public RegisterQualification findByNameAndReaderNo(String name, String readerNo) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "findByNameAndReaderNo",
            new java.util.HashMap<String, String>() {{
                put("name", name);
                put("readerNo", readerNo);
            }});
    }

    public int addQualification(RegisterQualification qualification) {
        return sqlSessionTemplate.insert(NAMESPACE + "addQualification", qualification);
    }

    public int deleteQualification(long id) {
        return sqlSessionTemplate.delete(NAMESPACE + "deleteQualification", id);
    }

    public int updateStatus(long id, int status) {
        java.util.HashMap<String, Object> map = new java.util.HashMap<>();
        map.put("id", id);
        map.put("status", status);
        return sqlSessionTemplate.update(NAMESPACE + "updateStatus", map);
    }

    public RegisterQualification getQualification(long id) {
        return sqlSessionTemplate.selectOne(NAMESPACE + "getQualification", id);
    }
}
