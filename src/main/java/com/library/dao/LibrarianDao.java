/**
 * 作用：馆员数据访问层
 */
package com.library.dao;

import com.library.bean.Librarian;
import org.apache.ibatis.annotations.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LibrarianDao {

    /**
     * 根据工号和密码登录
     */
    Librarian login(@Param("employeeNo") String employeeNo, @Param("password") String password);

    /**
     * 根据ID获取馆员
     */
    Librarian getLibrarianById(Long libId);

    /**
     * 获取所有馆员
     */
    List<Librarian> getAllLibrarians();

    /**
     * 新增馆员
     */
    int addLibrarian(Librarian librarian);

    /**
     * 更新馆员
     */
    int updateLibrarian(Librarian librarian);

    /**
     * 删除馆员
     */
    int deleteLibrarian(Long libId);

    /**
     * 更新馆员状态
     */
    int updateStatus(@Param("libId") Long libId, @Param("status") Integer status);

    /**
     * 检查工号是否存在
     */
    int existsEmployeeNo(String employeeNo);
}
