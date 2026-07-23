package com.library.controller;

import com.library.bean.Announcement;
import com.library.bean.AnnualReport;
import com.library.bean.Book;
import com.library.bean.Message;
import com.library.bean.ReaderCard;
import com.library.bean.ReaderInfo;
import com.library.service.AnnouncementService;
import com.library.service.BookService;
import com.library.service.CreditService;
import com.library.service.FavoriteService;
import com.library.service.LendService;
import com.library.service.LoginService;
import com.library.service.MessageService;
import com.library.service.PurchaseService;
import com.library.service.RankService;
import com.library.service.ReaderInfoService;
import com.library.service.ReaderCardService;
import com.library.service.RecommendationService;
import com.library.service.ReservationService;
import com.library.service.ReviewService;
import com.library.service.AnnualReportService;
import com.library.service.UserProfileService;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.ResponseStatus;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 微信小程序统一 JSON API；复用网页版 Service，保证两端业务规则一致。 */
@Controller
@RequestMapping("/api/v1")
@ResponseBody
public class ApiController {
    @Autowired private LoginService loginService;
    @Autowired private ReaderInfoService readerInfoService;
    @Autowired private ReaderCardService readerCardService;
    @Autowired private CreditService creditService;
    @Autowired private BookService bookService;
    @Autowired private LendService lendService;
    @Autowired private ReservationService reservationService;
    @Autowired private AnnouncementService announcementService;
    @Autowired private FavoriteService favoriteService;
    @Autowired private ReviewService reviewService;
    @Autowired private RecommendationService recommendationService;
    @Autowired private RankService rankService;
    @Autowired private MessageService messageService;
    @Autowired private PurchaseService purchaseService;
    @Autowired private AnnualReportService annualReportService;
    @Autowired private UserProfileService userProfileService;
    @Autowired private AiController aiController;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @RequestMapping(value = "/auth/login", method = RequestMethod.POST)
    public Map<String, Object> login(@RequestBody LoginBody body, HttpServletRequest request) {
        if (body == null || body.readerId == null || isBlank(body.password)) {
            return ApiResponse.fail(400, "请输入读者编号和密码");
        }
        if (!loginService.hasMatchReader(body.readerId, body.password)) {
            return ApiResponse.fail(1001, "读者编号或密码错误");
        }
        HttpSession old = request.getSession(false);
        if (old != null) old.invalidate();
        ReaderCard card = loginService.findReaderCardByReaderId(body.readerId);
        ReaderInfo info = readerInfoService.getReaderInfo(body.readerId);
        HttpSession session = request.getSession(true);
        session.setAttribute("readercard", card);
        if (info != null && info.getRoleId() != null) {
            session.setAttribute("roleId", info.getRoleId());
            session.setAttribute("roleName", info.getRoleName());
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("reader", info);
        data.put("sessionId", session.getId());
        return ApiResponse.ok("登录成功", data);
    }

    @RequestMapping(value = "/auth/register", method = RequestMethod.POST)
    public Map<String, Object> register(@RequestBody RegisterBody body) {
        if (body == null || isBlank(body.name) || isBlank(body.sex) || isBlank(body.birth)
                || isBlank(body.address) || isBlank(body.readerNo) || isBlank(body.password)) {
            throw new IllegalArgumentException("请完整填写注册信息");
        }
        String readerNo = body.readerNo.trim();
        if (!readerNo.matches("^[01]\\d{7}$")) {
            throw new IllegalArgumentException("学号/工号须为 8 位数字：学生 0 开头，老师 1 开头");
        }
        if (!"男".equals(body.sex) && !"女".equals(body.sex)) {
            throw new IllegalArgumentException("性别只能选择男或女");
        }
        if (body.password.length() < 6) {
            throw new IllegalArgumentException("密码至少 6 位");
        }

        ReaderInfo reader = new ReaderInfo();
        reader.setName(body.name.trim());
        reader.setSex(body.sex);
        reader.setBirth(parseDate(body.birth, null));
        reader.setAddress(body.address.trim());
        reader.setReaderNo(readerNo);
        reader.setReaderType(readerNo.startsWith("1") ? "老师" : "学生");

        long readerId = readerInfoService.addReaderInfo(reader);
        if (readerId <= 0) return ApiResponse.fail(1002, "注册失败，请稍后重试");
        reader.setReaderId(readerId);
        if (!readerCardService.addReaderCard(reader, body.password)) {
            readerInfoService.deleteReaderInfo(readerId);
            return ApiResponse.fail(1002, "注册失败，请稍后重试");
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("readerId", readerId);
        return ApiResponse.ok("注册成功", data);
    }

    @RequestMapping(value = "/auth/logout", method = RequestMethod.POST)
    public Map<String, Object> logout(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
        return ApiResponse.ok("已退出登录", null);
    }

    @RequestMapping(value = "/me", method = RequestMethod.GET)
    public Map<String, Object> me(HttpServletRequest request) {
        long readerId = readerId(request);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("reader", readerInfoService.getReaderInfo(readerId));
        data.put("credit", creditService.getCreditInfo(readerId));
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/home", method = RequestMethod.GET)
    public Map<String, Object> home(HttpServletRequest request) {
        long id = readerId(request);
        HttpSession session = request.getSession(false);
        String roleName = String.valueOf(session.getAttribute("roleName"));
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("reader", readerInfoService.getReaderInfo(id));
        data.put("credit", creditService.getCreditInfo(id));
        data.put("unreadCount", messageService.unreadCount(id));
        data.put("announcements", announcementService.listLatestPublishedForRole(roleName, 4));
        data.put("recommendedBooks", bookService.getRecommendedBooks(6));
        try {
            data.put("personalizedBooks", recommendationService.getPersonalized(id, 6));
        } catch (RuntimeException ignored) {
            data.put("personalizedBooks", recommendationService.getHotRecommendations(6));
        }
        AnnualReport report = annualReportService.getOrGenerate(id, annualReportService.currentYear());
        data.put("annualSummary", annualReportData(report));
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/books", method = RequestMethod.GET)
    public Map<String, Object> books(@RequestParam(value = "keyword", required = false) String keyword) {
        List<Book> books = isBlank(keyword) ? bookService.getAllBooks() : bookService.queryBook(keyword.trim());
        return ApiResponse.ok(books);
    }

    @RequestMapping(value = "/books/{bookId}", method = RequestMethod.GET)
    public Map<String, Object> bookDetail(@PathVariable("bookId") long bookId, HttpServletRequest request) {
        requirePositive(bookId, "bookId");
        Book book = bookService.getBook(bookId);
        if (book == null) return ApiResponse.fail(404, "图书不存在");
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("book", book);
        data.put("favorite", favoriteService.isFavorite(readerId(request), bookId));
        data.put("averageRating", reviewService.getAverageRating(bookId));
        data.put("ratingCount", reviewService.getRatingCount(bookId));
        data.put("reviews", reviewService.listVisibleByBook(bookId));
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/lends", method = RequestMethod.GET)
    public Map<String, Object> lends(HttpServletRequest request) {
        return ApiResponse.ok(lendService.myLendList(readerId(request)));
    }

    @RequestMapping(value = "/lends", method = RequestMethod.POST)
    public Map<String, Object> borrow(@RequestBody BookBody body, HttpServletRequest request) {
        requireBookBody(body);
        boolean ok = lendService.lendBook(body.bookId, readerId(request));
        return ok ? ApiResponse.ok("借阅成功", null) : ApiResponse.fail(2001, "借阅失败，请检查库存、信用分和借阅上限");
    }

    @RequestMapping(value = "/lends/{bookId}/return", method = RequestMethod.POST)
    public Map<String, Object> returnBook(@PathVariable("bookId") long bookId, HttpServletRequest request) {
        requirePositive(bookId, "bookId");
        boolean ok = lendService.returnBook(bookId, readerId(request));
        return ok ? ApiResponse.ok("还书成功", null) : ApiResponse.fail(2002, "未找到可归还的借阅记录");
    }

    @RequestMapping(value = "/reservations", method = RequestMethod.GET)
    public Map<String, Object> reservations(HttpServletRequest request) {
        return ApiResponse.ok(reservationService.listByReader(readerId(request)));
    }

    @RequestMapping(value = "/reservations", method = RequestMethod.POST)
    public Map<String, Object> reserve(@RequestBody BookBody body, HttpServletRequest request) {
        requireBookBody(body);
        Map<String, Object> result = reservationService.reserve(readerId(request), body.bookId);
        return Boolean.TRUE.equals(result.get("ok")) ? ApiResponse.ok(String.valueOf(result.get("msg")), result)
                : ApiResponse.fail(3001, String.valueOf(result.get("msg")));
    }

    @RequestMapping(value = "/reservations/{reservationId}", method = RequestMethod.DELETE)
    public Map<String, Object> cancelReservation(@PathVariable("reservationId") long reservationId,
                                                  HttpServletRequest request) {
        requirePositive(reservationId, "reservationId");
        boolean ok = reservationService.cancelByReader(reservationId, readerId(request));
        return ok ? ApiResponse.ok("预约已取消", null) : ApiResponse.fail(3002, "预约不存在或不属于当前读者");
    }

    @RequestMapping(value = "/announcements", method = RequestMethod.GET)
    public Map<String, Object> announcements(HttpServletRequest request) {
        Object role = request.getSession().getAttribute("roleName");
        return ApiResponse.ok(announcementService.listPublishedForRole(role == null ? "STUDENT" : role.toString()));
    }

    @RequestMapping(value = "/announcements/{announcementId}", method = RequestMethod.GET)
    public Map<String, Object> announcement(@PathVariable("announcementId") long id) {
        requirePositive(id, "announcementId");
        Announcement item = announcementService.getById(id);
        return announcementService.isPublished(item) ? ApiResponse.ok(item) : ApiResponse.fail(404, "公告不存在");
    }

    @RequestMapping(value = "/favorites", method = RequestMethod.GET)
    public Map<String, Object> favorites(HttpServletRequest request) {
        return ApiResponse.ok(favoriteService.listByReader(readerId(request)));
    }

    @RequestMapping(value = "/favorites", method = RequestMethod.POST)
    public Map<String, Object> addFavorite(@RequestBody BookBody body, HttpServletRequest request) {
        requireBookBody(body);
        boolean state = favoriteService.setFavorite(readerId(request), body.bookId, true);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("favorite", state);
        return ApiResponse.ok("收藏成功", data);
    }

    @RequestMapping(value = "/favorites/{bookId}", method = RequestMethod.DELETE)
    public Map<String, Object> removeFavorite(@PathVariable("bookId") long bookId, HttpServletRequest request) {
        requirePositive(bookId, "bookId");
        boolean state = favoriteService.setFavorite(readerId(request), bookId, false);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("favorite", state);
        return ApiResponse.ok("已取消收藏", data);
    }

    @RequestMapping(value = "/books/{bookId}/reviews", method = RequestMethod.GET)
    public Map<String, Object> reviews(@PathVariable("bookId") long bookId) {
        requirePositive(bookId, "bookId");
        return ApiResponse.ok(reviewService.listVisibleByBook(bookId));
    }

    @RequestMapping(value = "/reviews", method = RequestMethod.POST)
    public Map<String, Object> review(@RequestBody ReviewBody body, HttpServletRequest request) {
        if (body == null || body.bookId == null) throw new IllegalArgumentException("缺少 bookId");
        requirePositive(body.bookId, "bookId");
        reviewService.submit(readerId(request), body.bookId, body.score, body.content);
        return ApiResponse.ok("评论提交成功", null);
    }

    @RequestMapping(value = "/recommendations", method = RequestMethod.GET)
    public Map<String, Object> recommendations(@RequestParam(value = "limit", defaultValue = "10") int limit,
                                                HttpServletRequest request) {
        int safeLimit = Math.max(1, Math.min(limit, 20));
        long currentReaderId = readerId(request);
        try {
            return ApiResponse.ok(recommendationService.getPersonalized(currentReaderId, safeLimit));
        } catch (RuntimeException ignored) {
            // AI 向量表或外部服务尚未就绪时，仍给小程序返回系统内的热门图书。
            return ApiResponse.ok("个性化推荐暂不可用，已返回热门图书",
                    recommendationService.getHotRecommendations(safeLimit));
        }
    }

    @RequestMapping(value = "/rankings", method = RequestMethod.GET)
    public Map<String, Object> rankings(@RequestParam(value = "type", required = false) String type,
                                         @RequestParam(value = "limit", defaultValue = "20") int limit) {
        String normalized = rankService.normalizeType(type);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("type", normalized);
        data.put("items", rankService.list(normalized, Math.max(1, Math.min(limit, 50))));
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/messages", method = RequestMethod.GET)
    public Map<String, Object> messages(@RequestParam(value = "type", defaultValue = "all") String type,
                                         HttpServletRequest request) {
        long id = readerId(request);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("items", messageService.listByReader(id, isBlank(type) ? "all" : type));
        data.put("unreadCount", messageService.unreadCount(id));
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/messages/read-all", method = RequestMethod.POST)
    public Map<String, Object> readAllMessages(HttpServletRequest request) {
        int count = messageService.markAllRead(readerId(request));
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("updated", count);
        return ApiResponse.ok("已全部标记为已读", data);
    }

    @RequestMapping(value = "/messages/{messageId}/read", method = RequestMethod.POST)
    public Map<String, Object> readMessage(@PathVariable("messageId") long messageId,
                                            HttpServletRequest request) {
        requireOwnedMessage(messageId, request);
        return messageService.markRead(messageId) ? ApiResponse.ok("已标记为已读", null)
                : ApiResponse.fail(4001, "消息不存在");
    }

    @RequestMapping(value = "/messages/{messageId}", method = RequestMethod.DELETE)
    public Map<String, Object> deleteMessage(@PathVariable("messageId") long messageId,
                                              HttpServletRequest request) {
        requireOwnedMessage(messageId, request);
        return messageService.deleteOne(messageId) ? ApiResponse.ok("消息已删除", null)
                : ApiResponse.fail(4002, "消息不存在");
    }

    @RequestMapping(value = "/credit", method = RequestMethod.GET)
    public Map<String, Object> credit(HttpServletRequest request) {
        long id = readerId(request);
        Map<String, Object> data = new LinkedHashMap<>();
        Map<String, Object> info = creditService.getCreditInfo(id);
        data.put("info", info);
        data.put("borrowLimit", creditService.getBorrowLimit(id));
        data.put("borrowDays", creditService.getBorrowDays(id));
        data.put("minCreditScore", creditService.getMinCreditScore(id));
        data.put("finePerDay", creditService.getFinePerDay(id));
        data.put("hasPermission", creditService.hasBorrowPermission(id));
        data.put("overdueItems", lendService.myOverdue(id));
        Object events = request.getSession().getAttribute("creditEvents");
        data.put("events", events == null ? new ArrayList<>() : events);
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/purchases", method = RequestMethod.GET)
    public Map<String, Object> purchases(HttpServletRequest request) {
        return ApiResponse.ok(purchaseService.listByReader(readerId(request)));
    }

    @RequestMapping(value = "/purchases", method = RequestMethod.POST)
    public Map<String, Object> submitPurchase(@RequestBody PurchaseBody body, HttpServletRequest request) {
        if (body == null || isBlank(body.bookName)) throw new IllegalArgumentException("请填写书名");
        boolean ok = purchaseService.submit(readerId(request), body.bookName.trim(), body.isbn,
                body.author, body.publisher, body.reason);
        return ok ? ApiResponse.ok("荐购申请已提交，等待馆员处理", null)
                : ApiResponse.fail(5001, "请至少填写书名，并填写作者或推荐理由");
    }

    @RequestMapping(value = "/purchases/{suggestionId}", method = RequestMethod.DELETE)
    public Map<String, Object> withdrawPurchase(@PathVariable("suggestionId") long suggestionId,
                                                 HttpServletRequest request) {
        requirePositive(suggestionId, "suggestionId");
        boolean ok = purchaseService.withdraw(suggestionId, readerId(request));
        return ok ? ApiResponse.ok("荐购已撤回", null)
                : ApiResponse.fail(5002, "仅待审核状态的荐购可以撤回");
    }

    @RequestMapping(value = "/annual-reports", method = RequestMethod.GET)
    public Map<String, Object> annualReport(@RequestParam(value = "year", required = false) Integer year,
                                             HttpServletRequest request) {
        long id = readerId(request);
        int selectedYear = year == null ? annualReportService.currentYear() : year;
        Map<String, Object> data = annualReportData(annualReportService.getOrGenerate(id, selectedYear));
        data.put("history", annualReportService.listByReader(id));
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/profile", method = RequestMethod.GET)
    public Map<String, Object> profile(HttpServletRequest request) {
        long id = readerId(request);
        // 兴趣画像是派生统计；读者刚完成借阅、收藏或评论后，需要先刷新再展示。
        userProfileService.refreshOne(id);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("reader", readerInfoService.getReaderInfo(id));
        data.put("interest", userProfileService.getOrRefresh(id));
        data.put("categoryStats", userProfileService.categoryStats(id));
        data.put("authorStats", userProfileService.authorStats(id));
        return ApiResponse.ok(data);
    }

    @RequestMapping(value = "/profile", method = RequestMethod.PUT)
    public Map<String, Object> updateProfile(@RequestBody ProfileBody body, HttpServletRequest request) {
        if (body == null || isBlank(body.name) || isBlank(body.readerNo)) {
            throw new IllegalArgumentException("姓名和学号/工号不能为空");
        }
        long id = readerId(request);
        ReaderInfo current = readerInfoService.getReaderInfo(id);
        if (current == null) return ApiResponse.fail(404, "读者不存在");
        if (!validReaderNo(body.readerNo, current.getReaderType())) {
            throw new IllegalArgumentException("学号/工号须为 8 位数字：学生 0 开头，老师 1 开头");
        }
        ReaderInfo updated = new ReaderInfo();
        updated.setReaderId(id);
        updated.setName(body.name.trim());
        updated.setSex(isBlank(body.sex) ? current.getSex() : body.sex.trim());
        updated.setBirth(parseDate(body.birth, current.getBirth()));
        updated.setAddress(body.address == null ? "" : body.address.trim());
        updated.setReaderNo(body.readerNo.trim());
        updated.setReaderType(current.getReaderType());
        updated.setRoleId(current.getRoleId());
        updated.setRoleName(current.getRoleName());
        boolean ok = readerInfoService.editReaderInfo(updated) && readerInfoService.editReaderCard(updated);
        if (ok) request.getSession().setAttribute("readercard", loginService.findReaderCardByReaderId(id));
        return ok ? ApiResponse.ok("个人信息修改成功", readerInfoService.getReaderInfo(id))
                : ApiResponse.fail(6001, "个人信息修改失败");
    }

    @RequestMapping(value = "/password", method = RequestMethod.PUT)
    public Map<String, Object> updatePassword(@RequestBody PasswordBody body, HttpServletRequest request) {
        if (body == null || isBlank(body.oldPassword) || isBlank(body.newPassword)) {
            throw new IllegalArgumentException("旧密码和新密码不能为空");
        }
        if (body.newPassword.length() < 6) throw new IllegalArgumentException("新密码至少 6 位");
        if (!body.newPassword.equals(body.confirmPassword)) throw new IllegalArgumentException("两次新密码不一致");
        long id = readerId(request);
        if (!body.oldPassword.equals(loginService.getReaderPassword(id))) {
            return ApiResponse.fail(6002, "旧密码错误");
        }
        return loginService.readerRePassword(id, body.newPassword)
                ? ApiResponse.ok("密码修改成功", null) : ApiResponse.fail(6003, "密码修改失败");
    }

    @RequestMapping(value = "/ai/chat", method = RequestMethod.POST)
    public Map<String, Object> aiChat(@RequestBody ChatBody body, HttpServletRequest request) {
        if (body == null || isBlank(body.message)) throw new IllegalArgumentException("请输入你的阅读需求");
        long id = readerId(request);
        String message = body.message.trim();
        if (shouldUseSafeAi(message)) {
            return ApiResponse.ok("已使用本地馆藏服务回答", safeAiFallback(message, id));
        }
        try {
            Map<String, Object> result = aiController.chat(message, request.getSession());
            if (!Boolean.FALSE.equals(result.get("success"))) return ApiResponse.ok(result);
        } catch (RuntimeException ignored) {
            // 其他成员负责的向量表或外部 AI 暂不可用时，转入小程序安全降级。
        }
        return ApiResponse.ok("AI 智能检索暂不可用，已使用基础馆藏服务回答", safeAiFallback(message, id));
    }

    private long readerId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        ReaderCard card = session == null ? null : (ReaderCard) session.getAttribute("readercard");
        if (card == null) throw new NotLoggedInException();
        return card.getReaderId();
    }

    private void requireBookBody(BookBody body) {
        if (body == null || body.bookId == null) throw new IllegalArgumentException("缺少 bookId");
        requirePositive(body.bookId, "bookId");
    }

    private void requirePositive(long value, String fieldName) {
        if (value <= 0) throw new IllegalArgumentException(fieldName + " 必须大于 0");
    }

    private void requireOwnedMessage(long messageId, HttpServletRequest request) {
        requirePositive(messageId, "messageId");
        long id = readerId(request);
        for (Message message : messageService.listByReader(id, "all")) {
            if (message.getMsgId() != null && message.getMsgId() == messageId) return;
        }
        throw new IllegalArgumentException("消息不存在或不属于当前读者");
    }

    private Map<String, Object> annualReportData(AnnualReport report) {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("reportId", report.getReportId());
        data.put("year", report.getYear());
        data.put("totalBorrowed", report.getTotalBorrowed());
        data.put("categoryStats", readJsonList(report.getCategoryStatsJson()));
        data.put("monthlyStats", readJsonList(report.getMonthlyStatsJson()));
        data.put("radarData", readJsonList(report.getRadarDataJson()));
        data.put("recommendBooks", readJsonList(report.getRecommendBooksJson()));
        data.put("generateDate", report.getGenerateDate());
        return data;
    }

    private List<Object> readJsonList(String json) {
        if (isBlank(json)) return new ArrayList<>();
        try {
            return objectMapper.readValue(json, new TypeReference<List<Object>>() {});
        } catch (Exception ignored) {
            return new ArrayList<>();
        }
    }

    private boolean validReaderNo(String readerNo, String readerType) {
        return readerNo != null && ("老师".equals(readerType) ? readerNo.matches("^1\\d{7}$")
                : readerNo.matches("^0\\d{7}$"));
    }

    private Date parseDate(String value, Date fallback) {
        if (isBlank(value)) return fallback;
        SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd");
        format.setLenient(false);
        try {
            return format.parse(value);
        } catch (ParseException e) {
            throw new IllegalArgumentException("出生日期格式应为 yyyy-MM-dd");
        }
    }

    private Map<String, Object> safeAiFallback(String message, long id) {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("success", true);
        result.put("intent", "fallback");
        List<?> books;
        if (containsAny(message, "你好", "您好", "嗨", "hello", "hi")) {
            result.put("reply", "你好！AI 智能检索正在维护，我仍然可以帮你查询馆藏、推荐图书，以及查看借阅和收藏情况。");
            result.put("books", new ArrayList<>());
            return result;
        }
        if (containsAny(message, "我借", "借了哪些", "借阅情况", "借阅记录")) {
            books = lendService.myLendList(id);
            result.put("reply", books.isEmpty() ? "你目前没有借阅记录。" : "查询到你的借阅记录如下：");
            result.put("books", books);
            result.put("intent", "myLends");
            return result;
        }
        if (containsAny(message, "我的收藏", "收藏了哪些", "收藏记录")) {
            books = favoriteService.listByReader(id);
            result.put("reply", books.isEmpty() ? "你目前还没有收藏图书。" : "查询到你收藏的图书如下：");
            result.put("books", books);
            result.put("intent", "favorites");
            return result;
        }
        if (containsAny(message, "推荐", "好书", "看什么")) {
            try {
                books = recommendationService.getPersonalized(id, 8);
            } catch (RuntimeException ignored) {
                books = recommendationService.getHotRecommendations(8);
            }
            result.put("reply", books.isEmpty() ? "暂时没有推荐数据，你可以先到热门榜单看看。" : "智能推荐暂时不可用，先为你推荐这些热门图书：");
            result.put("books", books);
            result.put("intent", "recommend");
            return result;
        }
        String keyword = fallbackKeyword(message);
        books = bookService.queryBook(keyword);
        result.put("reply", books.isEmpty() ? "暂时没有找到匹配图书，请换一个更简短的书名、作者或关键词。"
                : "通过基础馆藏查询找到了这些相关图书：");
        result.put("books", books);
        result.put("intent", "search");
        return result;
    }

    private boolean containsAny(String text, String... words) {
        String lower = text.toLowerCase();
        for (String word : words) if (lower.contains(word.toLowerCase())) return true;
        return false;
    }

    private boolean shouldUseSafeAi(String message) {
        return containsAny(message, "你好", "您好", "嗨", "hello", "hi",
                "我借", "借了哪些", "借阅情况", "借阅记录",
                "我的收藏", "收藏了哪些", "收藏记录",
                "推荐", "好书", "看什么",
                "找", "搜索", "查询", "我想学", "我想学习", "我想看", "我想读", "我想了解",
                "讲了什么", "讲什么", "内容是什么", "这本书怎么样");
    }

    private String fallbackKeyword(String message) {
        String value = message.trim();
        String[] prefixes = {"我想学习", "我想学", "我想看", "我想读", "我想了解", "帮我找", "搜索", "查找", "找一本"};
        for (String prefix : prefixes) {
            if (value.startsWith(prefix)) {
                value = value.substring(prefix.length()).trim();
                break;
            }
        }
        String[] suffixes = {"方面的书籍", "方面的书", "相关图书", "相关书籍", "的书籍", "的书", "讲了什么", "讲什么", "内容是什么", "怎么样", "入门"};
        for (String suffix : suffixes) {
            if (value.endsWith(suffix)) {
                value = value.substring(0, value.length() - suffix.length()).trim();
                break;
            }
        }
        return value.isEmpty() ? message : value;
    }

    private boolean isBlank(String value) { return value == null || value.trim().isEmpty(); }

    @ExceptionHandler(NotLoggedInException.class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    public Map<String, Object> unauthenticated() { return ApiResponse.fail(401, "请先登录"); }

    @ExceptionHandler(IllegalArgumentException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public Map<String, Object> badRequest(IllegalArgumentException e) { return ApiResponse.fail(400, e.getMessage()); }

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public Map<String, Object> serverError() { return ApiResponse.fail(500, "服务器处理请求失败"); }

    public static class LoginBody { public Long readerId; public String password; }
    public static class RegisterBody {
        public String name;
        public String sex;
        public String birth;
        public String address;
        public String readerNo;
        public String password;
    }
    public static class BookBody { public Long bookId; }
    public static class ReviewBody { public Long bookId; public Integer score; public String content; }
    public static class PurchaseBody { public String bookName; public String isbn; public String author; public String publisher; public String reason; }
    public static class ProfileBody { public String name; public String sex; public String birth; public String address; public String readerNo; }
    public static class PasswordBody { public String oldPassword; public String newPassword; public String confirmPassword; }
    public static class ChatBody { public String message; }
    private static class NotLoggedInException extends RuntimeException {}
}
