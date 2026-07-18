/**
 * 作用：公告管理服务层，负责公告状态和输入校验。
 */
package com.library.service;

import com.library.bean.Announcement;
import com.library.dao.AnnouncementDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
public class AnnouncementService {

    public static final String STATUS_DRAFT = "DRAFT";
    public static final String STATUS_PUBLISHED = "PUBLISHED";

    @Autowired
    private AnnouncementDao announcementDao;
    @Autowired
    private RedisCacheService redisCacheService;

    public List<Announcement> listAll() {
        return announcementDao.listAll();
    }

    public List<Announcement> listPublished() {
        return redisCacheService.getOrLoad("announcement:published:all", new java.util.concurrent.Callable<ArrayList<Announcement>>() {
            @Override
            public ArrayList<Announcement> call() {
                return new ArrayList<>(announcementDao.listPublished());
            }
        });
    }

    public List<Announcement> listPublishedForRole(String roleName) {
        final String role = toTargetRole(roleName);
        return redisCacheService.getOrLoad("announcement:published:role:" + role, new java.util.concurrent.Callable<ArrayList<Announcement>>() {
            @Override
            public ArrayList<Announcement> call() {
                return new ArrayList<>(announcementDao.listPublishedForRole(role));
            }
        });
    }

    public List<Announcement> listLatestPublished(int limit) {
        final int safeLimit = limit <= 0 ? 5 : limit;
        return redisCacheService.getOrLoad("announcement:latest:" + safeLimit, new java.util.concurrent.Callable<ArrayList<Announcement>>() {
            @Override
            public ArrayList<Announcement> call() {
                return new ArrayList<>(announcementDao.listLatestPublished(safeLimit));
            }
        });
    }

    public List<Announcement> listLatestPublishedForRole(String roleName, int limit) {
        final String role = toTargetRole(roleName);
        final int safeLimit = limit <= 0 ? 5 : limit;
        return redisCacheService.getOrLoad("announcement:latest:role:" + role + ":" + safeLimit, new java.util.concurrent.Callable<ArrayList<Announcement>>() {
            @Override
            public ArrayList<Announcement> call() {
                return new ArrayList<>(announcementDao.listLatestPublishedForRole(role, safeLimit));
            }
        });
    }

    public Announcement getById(long annId) {
        final long id = annId;
        return redisCacheService.getOrLoad("announcement:detail:" + id, new java.util.concurrent.Callable<Announcement>() {
            @Override
            public Announcement call() {
                return announcementDao.getById(id);
            }
        });
    }

    public boolean add(Announcement announcement) {
        normalize(announcement);
        boolean ok = announcementDao.add(announcement) > 0;
        if (ok) {
            invalidateAnnouncementCache();
        }
        return ok;
    }

    public boolean update(Announcement announcement) {
        normalize(announcement);
        boolean ok = announcementDao.update(announcement) > 0;
        if (ok) {
            invalidateAnnouncementCache();
        }
        return ok;
    }

    public boolean delete(long annId) {
        boolean ok = announcementDao.delete(annId) > 0;
        if (ok) {
            invalidateAnnouncementCache();
        }
        return ok;
    }

    public boolean updateStatus(long annId, String status) {
        boolean ok = announcementDao.updateStatus(annId, normalizeStatus(status)) > 0;
        if (ok) {
            invalidateAnnouncementCache();
        }
        return ok;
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

    private void invalidateAnnouncementCache() {
        redisCacheService.invalidatePrefix("announcement:");
        redisCacheService.invalidatePrefix("home:");
    }
}
