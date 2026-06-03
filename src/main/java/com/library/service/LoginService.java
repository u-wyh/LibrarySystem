/**
 * 作用：登录业务服务层，统一管理员与读者身份认证逻辑。
 */
package com.library.service;

import com.library.bean.Admin;
import com.library.bean.ReaderCard;
import com.library.bean.ReaderInfo;
import com.library.dao.AdminDao;
import com.library.dao.ReaderCardDao;
import com.library.dao.ReaderInfoDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class LoginService {

    @Autowired
    private ReaderCardDao readerCardDao;
    @Autowired
    private AdminDao adminDao;
    @Autowired
    private ReaderInfoDao readerInfoDao;

    /**
     * 校验读者账号与密码是否匹配。
     */
    public boolean hasMatchReader(long readerId,String password){
        return  readerCardDao.getIdMatchCount(readerId, password)>0;
    }

    /**
     * 根据管理员编号获取用户名。
     */
    public String getAdminUsername(long adminId) {
        return adminDao.getUsername(adminId);
    }

    /**
     * 根据读者编号查询借阅证信息。
     */
    public ReaderCard findReaderCardByReaderId(long readerId){
        return readerCardDao.findReaderByReaderId(readerId);
    }

    /**
     * 校验管理员账号与密码是否匹配。
     */
    public boolean hasMatchAdmin(long adminId,String password){
        return adminDao.getMatchCount(adminId, password) == 1;
    }

    /**
     * 修改管理员密码。
     */
    public boolean adminRePassword(long adminId, String newPassword){
        return adminDao.resetPassword(adminId,newPassword)>0;
    }
    /**
     * 根据管理员编号获取密码。
     */
    public String getAdminPassword(long adminId){
        return adminDao.getPassword(adminId);
    }

    /**
     * 修改读者密码。
     */
    public boolean readerRePassword(long readerId, String newPassword) {
        return readerCardDao.resetPassword(readerId, newPassword) > 0;
    }

    /**
     * 根据读者编号获取密码。
     */
    public String getReaderPassword(long readerId) {
        return readerCardDao.getPassword(readerId);
    }

    /**
     * 根据管理员编号获取管理员信息（包含角色）
     */
    public Admin findAdminByAdminId(long adminId) {
        Admin admin = adminDao.getAdminById(adminId);
        if (admin == null) return null;
        if (admin.getRoleId() == null) {
            admin.setRoleId(1);
            admin.setRoleName("SYSTEM_ADMIN");
        }
        return admin;
    }

    /**
     * 根据读者编号获取读者信息（包含角色）
     */
    public ReaderInfo findReaderInfoByReaderId(long readerId) {
        ReaderInfo info = readerInfoDao.findReaderInfoByReaderId(readerId);
        if (info != null) {
            // 根据reader_type设置roleId
            if (info.getReaderType() != null) {
                if ("老师".equals(info.getReaderType())) {
                    info.setRoleId(3);
                    info.setRoleName("TEACHER");
                } else {
                    info.setRoleId(4);
                    info.setRoleName("STUDENT");
                }
            }
        }
        return info;
    }

}
