/**
 * 作用：图书荐购服务层。
 */
package com.library.service;

import com.library.bean.PurchaseSuggestion;
import com.library.dao.PurchaseDao;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class PurchaseService {

    @Autowired
    private PurchaseDao purchaseDao;

    public boolean submit(long readerId, String bookName, String isbn, String author, String publisher, String reason) {
        if (bookName == null || bookName.trim().isEmpty()) {
            return false;
        }
        if ((author == null || author.trim().isEmpty()) && (reason == null || reason.trim().isEmpty())) {
            return false;
        }
        PurchaseSuggestion s = new PurchaseSuggestion();
        s.setReaderId(readerId);
        s.setBookName(bookName.trim());
        s.setIsbn(normalize(isbn));
        s.setAuthor(normalize(author));
        s.setPublisher(normalize(publisher));
        s.setReason(normalize(reason));
        return purchaseDao.addSuggestion(s) > 0;
    }

    public List<PurchaseSuggestion> listByReader(long readerId) {
        return purchaseDao.listByReader(readerId);
    }

    public List<PurchaseSuggestion> listAll() {
        return purchaseDao.listAll();
    }

    public boolean audit(long suggId, String status) {
        return audit(suggId, status, null, null);
    }

    public boolean audit(long suggId, String status, String auditOpinion, String auditorName) {
        if (!"已通过".equals(status) && !"已驳回".equals(status)) {
            return false;
        }
        Map<String, Object> p = new HashMap<>();
        p.put("suggId", suggId);
        p.put("status", status);
        p.put("auditOpinion", normalize(auditOpinion));
        p.put("auditorName", normalize(auditorName));
        return purchaseDao.auditSuggestion(p) > 0;
    }

    public Map<String, Object> stats() {
        return purchaseDao.suggestionStats();
    }

    /**
     * 撤回自己的荐购（仅限待审核状态）。
     */
    public boolean withdraw(long suggId, long readerId) {
        return purchaseDao.deleteSuggestion(suggId, readerId) > 0;
    }

    private String normalize(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
