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

    public List<RegisterQualification> getAllQualifications() {
        return registerQualificationDao.getAllQualifications();
    }

    public boolean checkQualification(String name, String readerNo) {
        RegisterQualification qualification = registerQualificationDao.findByNameAndReaderNo(name, readerNo);
        return qualification != null && qualification.getStatus() == 0;
    }

    public boolean addQualification(RegisterQualification qualification) {
        return registerQualificationDao.addQualification(qualification) > 0;
    }

    public boolean deleteQualification(long id) {
        return registerQualificationDao.deleteQualification(id) > 0;
    }

    public boolean markAsRegistered(long id) {
        return registerQualificationDao.updateStatus(id, 1) > 0;
    }

    public boolean markAsUnused(long id) {
        return registerQualificationDao.updateStatus(id, 0) > 0;
    }

    public RegisterQualification getQualification(long id) {
        return registerQualificationDao.getQualification(id);
    }

    public RegisterQualification findByNameAndReaderNo(String name, String readerNo) {
        return registerQualificationDao.findByNameAndReaderNo(name, readerNo);
    }
}
