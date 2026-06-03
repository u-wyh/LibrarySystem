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

    public boolean submit(long readerId, String bookName, String isbn, String author, String reason) {
        if (bookName == null || bookName.trim().isEmpty()) {
            return false;
        }
        PurchaseSuggestion s = new PurchaseSuggestion();
        s.setReaderId(readerId);
        s.setBookName(bookName.trim());
        s.setIsbn(isbn);
        s.setAuthor(author);
        s.setReason(reason);
        return purchaseDao.addSuggestion(s) > 0;
    }

    public List<PurchaseSuggestion> listByReader(long readerId) {
        return purchaseDao.listByReader(readerId);
    }

    public List<PurchaseSuggestion> listAll() {
        return purchaseDao.listAll();
    }

    public boolean audit(long suggId, String status) {
        if (!"已通过".equals(status) && !"已驳回".equals(status)) {
            return false;
        }
        Map<String, Object> p = new HashMap<>();
        p.put("suggId", suggId);
        p.put("status", status);
        return purchaseDao.auditSuggestion(p) > 0;
    }

    public Map<String, Object> stats() {
        return purchaseDao.suggestionStats();
    }
}
