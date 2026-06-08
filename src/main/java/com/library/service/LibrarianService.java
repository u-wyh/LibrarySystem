/**
 * 作用：馆员服务层
 */
package com.library.service;

import com.library.bean.Librarian;
import com.library.dao.LibrarianDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class LibrarianService {

    @Autowired
    private LibrarianDao librarianDao;

    /**
     * 馆员登录
     */
    public Librarian login(String employeeNo, String password) {
        return librarianDao.login(employeeNo, password);
    }

    /**
     * 根据ID获取馆员
     */
    public Librarian getLibrarianById(Long libId) {
        return librarianDao.getLibrarianById(libId);
    }

    /**
     * 获取所有馆员
     */
    public List<Librarian> getAllLibrarians() {
        return librarianDao.getAllLibrarians();
    }

    /**
     * 新增馆员
     */
    public boolean addLibrarian(Librarian librarian) {
        // 检查工号是否存在
        if (librarianDao.existsEmployeeNo(librarian.getEmployeeNo()) > 0) {
            return false;
        }
        // 默认角色为馆员(2)
        if (librarian.getRoleId() == null) {
            librarian.setRoleId(2);
        }
        // 默认状态为启用(1)
        if (librarian.getStatus() == null) {
            librarian.setStatus(1);
        }
        return librarianDao.addLibrarian(librarian) > 0;
    }

    /**
     * 更新馆员
     */
    public boolean updateLibrarian(Librarian librarian) {
        return librarianDao.updateLibrarian(librarian) > 0;
    }

    /**
     * 删除馆员
     */
    public boolean deleteLibrarian(Long libId) {
        return librarianDao.deleteLibrarian(libId) > 0;
    }

    /**
     * 更新馆员状态
     */
    public boolean updateStatus(Long libId, Integer status) {
        return librarianDao.updateStatus(libId, status) > 0;
    }

    /**
     * 检查工号是否存在
     */
    public boolean existsEmployeeNo(String employeeNo) {
        return librarianDao.existsEmployeeNo(employeeNo) > 0;
    }
}
