/**
 * 作用：公告管理服务层，负责公告状态和输入校验。
 */
package com.library.service;

import com.library.bean.Announcement;
import com.library.dao.AnnouncementDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class AnnouncementService {

    public static final String STATUS_DRAFT = "DRAFT";
    public static final String STATUS_PUBLISHED = "PUBLISHED";

    @Autowired
    private AnnouncementDao announcementDao;

    public List<Announcement> listAll() {
        return announcementDao.listAll();
    }

    public List<Announcement> listPublished() {
        return announcementDao.listPublished();
    }

    public List<Announcement> listPublishedForRole(String roleName) {
        return announcementDao.listPublishedForRole(toTargetRole(roleName));
    }

    public List<Announcement> listLatestPublished(int limit) {
        return announcementDao.listLatestPublished(limit <= 0 ? 5 : limit);
    }

    public List<Announcement> listLatestPublishedForRole(String roleName, int limit) {
        return announcementDao.listLatestPublishedForRole(toTargetRole(roleName), limit <= 0 ? 5 : limit);
    }

    public Announcement getById(long annId) {
        return announcementDao.getById(annId);
    }

    public boolean add(Announcement announcement) {
        normalize(announcement);
        return announcementDao.add(announcement) > 0;
    }

    public boolean update(Announcement announcement) {
        normalize(announcement);
        return announcementDao.update(announcement) > 0;
    }

    public boolean delete(long annId) {
        return announcementDao.delete(annId) > 0;
    }

    public boolean updateStatus(long annId, String status) {
        return announcementDao.updateStatus(annId, normalizeStatus(status)) > 0;
    }

    public boolean isPublished(Announcement announcement) {
        return announcement != null && STATUS_PUBLISHED.equals(announcement.getStatus());
    }

    private void normalize(Announcement announcement) {
        if (announcement == null) {
            return;
        }
        announcement.setTitle(trimToEmpty(announcement.getTitle()));
        announcement.setContent(trimToEmpty(announcement.getContent()));
        announcement.setPublisherName(trimToEmpty(announcement.getPublisherName()));
        announcement.setStatus(normalizeStatus(announcement.getStatus()));
        announcement.setTargetRoles(normalizeTargetRoles(announcement.getTargetRoles()));
    }

    private String normalizeStatus(String status) {
        if (STATUS_DRAFT.equals(status)) {
            return status;
        }
        return STATUS_PUBLISHED;
    }

    public String normalizeTargetRoles(String targetRoles) {
        if (targetRoles == null || targetRoles.trim().isEmpty()) {
            return "ALL";
        }
        if (targetRoles.contains("ALL")) {
            return "ALL";
        }
        java.util.LinkedHashSet<String> roles = new java.util.LinkedHashSet<>();
        for (String role : targetRoles.split(",")) {
            String v = role.trim();
            if ("TEACHER".equals(v) || "STUDENT".equals(v) || "ADMIN".equals(v)) {
                roles.add(v);
            }
        }
        if (roles.isEmpty()) {
            return "ALL";
        }
        return String.join(",", roles);
    }

    private String toTargetRole(String roleName) {
        if ("TEACHER".equals(roleName)) {
            return "TEACHER";
        }
        if ("STUDENT".equals(roleName)) {
            return "STUDENT";
        }
        if ("SYSTEM_ADMIN".equals(roleName) || "LIBRARIAN".equals(roleName)) {
            return "ADMIN";
        }
        return "ALL";
    }

    private String trimToEmpty(String value) {
        return value == null ? "" : value.trim();
    }
}
