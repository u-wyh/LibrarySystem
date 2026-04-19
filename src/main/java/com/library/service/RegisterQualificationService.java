/**
 * 作用：注册资格业务服务层，负责资格校验、审批和名单维护。
 */
package com.library.service;

import com.library.bean.RegisterQualification;
import com.library.dao.RegisterQualificationDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class RegisterQualificationService {

    @Autowired
    private RegisterQualificationDao registerQualificationDao;

    /**
     * 获取全部注册资格列表。
     */
    public List<RegisterQualification> getAllQualifications() {
        return registerQualificationDao.getAllQualifications();
    }

    /**
     * 根据姓名和学工号判断是否具备可用注册资格。
     */
    public boolean checkQualification(String name, String readerNo) {
        RegisterQualification qualification = registerQualificationDao.findByNameAndReaderNo(name, readerNo);
        return qualification != null && qualification.getStatus() == 0;
    }

    /**
     * 新增注册资格记录。
     */
    public boolean addQualification(RegisterQualification qualification) {
        return registerQualificationDao.addQualification(qualification) > 0;
    }

    /**
     * 根据资格编号删除注册资格。
     */
    public boolean deleteQualification(long id) {
        return registerQualificationDao.deleteQualification(id) > 0;
    }

    /**
     * 将注册资格标记为已使用。
     */
    public boolean markAsRegistered(long id) {
        return registerQualificationDao.updateStatus(id, 1) > 0;
    }

    /**
     * 将注册资格标记为未使用。
     */
    public boolean markAsUnused(long id) {
        return registerQualificationDao.updateStatus(id, 0) > 0;
    }

    /**
     * 根据资格编号获取注册资格详情。
     */
    public RegisterQualification getQualification(long id) {
        return registerQualificationDao.getQualification(id);
    }

    /**
     * 根据姓名和学工号查询注册资格。
     */
    public RegisterQualification findByNameAndReaderNo(String name, String readerNo) {
        return registerQualificationDao.findByNameAndReaderNo(name, readerNo);
    }
}
