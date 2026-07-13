/**
 * 作用：图书模块控制器，处理图书查询、新增、编辑、删除、详情查看和批量导入请求。
 */
package com.library.controller;

import com.library.bean.Book;
import com.library.bean.Lend;
import com.library.bean.ReaderCard;
import com.library.service.BatchDataService;
import com.library.service.BehaviorService;
import com.library.service.BookService;
import com.library.service.FavoriteService;
import com.library.service.LendService;
import com.library.service.ReviewService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;

@Controller
public class BookController {
    @Autowired
    private BookService bookService;
    @Autowired
    private LendService lendService;
    @Autowired
    private BatchDataService batchDataService;
    @Autowired
    private FavoriteService favoriteService;
    @Autowired
    private ReviewService reviewService;
    @Autowired
    private BehaviorService behaviorService;

    /**
     * 将前端传入的出版日期字符串解析为Date对象。
     */
    private Date getDate(String pubstr) {
        try {
            SimpleDateFormat df = new SimpleDateFormat("yyyy-MM-dd");
            return df.parse(pubstr);
        } catch (ParseException e) {
            e.printStackTrace();
            return new Date();
        }
    }

    @RequestMapping("/querybook.html")
    /**
     * 按分类、作者和书名查询图书，并返回管理员图书列表页面。
     */
    public ModelAndView queryBookDo(@RequestParam(value = "classId", required = false) Integer classId,
                                    @RequestParam(value = "author", required = false) String author,
                                    @RequestParam(value = "bookName", required = false) String bookName) {
        ModelAndView modelAndView = new ModelAndView("admin_books");
        if (classId != null && classId <= 0) {
            classId = null;
        }
        modelAndView.addObject("classId", classId);
        modelAndView.addObject("author", author);
        modelAndView.addObject("bookName", bookName);

        if (bookService.matchBooksByConditions(classId, author, bookName)) {
            ArrayList<Book> books = bookService.queryBooksByConditions(classId, author, bookName);
            modelAndView.addObject("books", books);
        } else {
            modelAndView.addObject("books", new ArrayList<Book>());
            modelAndView.addObject("error", "没有匹配的图书");
        }
        return modelAndView;
    }

    @RequestMapping("/reader_querybook_do.html")
    /**
     * 按分类、作者和书名查询图书，并返回读者端图书列表页面。
     * 支持 mode=reserve 参数，在页面上切换为"预约"上下文（标题/操作列/提示）。
     */
    public ModelAndView readerQueryBookDo(@RequestParam(value = "classId", required = false) Integer classId,
                                          @RequestParam(value = "author", required = false) String author,
                                          @RequestParam(value = "bookName", required = false) String bookName,
                                          @RequestParam(value = "mode", required = false) String mode,
                                          HttpServletRequest request) {
        ModelAndView modelAndView = new ModelAndView("reader_books");
        if (classId != null && classId <= 0) {
            classId = null;
        }
        modelAndView.addObject("classId", classId);
        modelAndView.addObject("author", author);
        modelAndView.addObject("bookName", bookName);
        if ("reserve".equals(mode)) {
            modelAndView.addObject("mode", "reserve");
        }

        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard != null && hasSearchCondition(classId, author, bookName)) {
            String keyword = "分类:" + (classId == null ? "全部" : classId)
                    + " 作者:" + safeText(author) + " 书名:" + safeText(bookName);
            behaviorService.record(readerCard.getReaderId(), null, BehaviorService.SEARCH, keyword);
        }

        if (bookService.matchBooksByConditions(classId, author, bookName)) {
            ArrayList<Book> books = bookService.queryBooksByConditions(classId, author, bookName);
            modelAndView.addObject("books", books);
        } else {
            modelAndView.addObject("books", new ArrayList<Book>());
            modelAndView.addObject("error", "没有匹配的图书");
        }
        appendMyLendList(modelAndView, request);
        return modelAndView;
    }

    @RequestMapping("/admin_books.html")
    /**
     * 加载管理员端全部图书列表页面。
     */
    public ModelAndView adminBooks() {
        ArrayList<Book> books = bookService.getAllBooks();
        ModelAndView modelAndView = new ModelAndView("admin_books");
        modelAndView.addObject("books", books);
        return modelAndView;
    }

    @RequestMapping("/book_add.html")
    /**
     * 打开管理员端新增图书页面。
     */
    public ModelAndView addBook() {
        return new ModelAndView("admin_book_add");
    }

    @RequestMapping(value = "/book_import.html", method = RequestMethod.POST)
    /**
     * 接收上传文件并批量导入图书数据。
     */
    public String importBooks(@RequestParam("file") MultipartFile file, RedirectAttributes redirectAttributes) {
        BatchDataService.ImportReport report = batchDataService.importBooks(file);
        if (report.getSuccess() > 0) {
            redirectAttributes.addFlashAttribute(
                    "succ",
                    "图书导入完成，总计" + report.getTotal() + "条，成功" + report.getSuccess() + "条，失败" + report.getFail() + "条"
            );
        } else {
            redirectAttributes.addFlashAttribute(
                    "error",
                    "图书导入失败，" + (report.getErrors().isEmpty() ? "请检查文件格式" : report.getErrors().get(0))
            );
        }
        if (!report.getErrors().isEmpty()) {
            redirectAttributes.addFlashAttribute("errorDetail", report.getErrors());
        }
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/book_add_do.html")
    /**
     * 提交新增图书表单并保存图书记录。
     */
    public String addBookDo(@RequestParam(value = "pubstr") String pubstr, Book book, RedirectAttributes redirectAttributes) {
        book.setPubdate(getDate(pubstr));
        if (bookService.addBook(book)) {
            redirectAttributes.addFlashAttribute("succ", "图书添加成功");
        } else {
            redirectAttributes.addFlashAttribute("succ", "图书添加失败");
        }
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/updatebook.html")
    /**
     * 根据图书编号加载图书信息并打开编辑页面。
     */
    public ModelAndView bookEdit(HttpServletRequest request) {
        long bookId = Long.parseLong(request.getParameter("bookId"));
        Book book = bookService.getBook(bookId);
        ModelAndView modelAndView = new ModelAndView("admin_book_edit");
        modelAndView.addObject("detail", book);
        return modelAndView;
    }

    @RequestMapping("/book_edit_do.html")
    /**
     * 提交图书编辑内容并更新图书信息。
     */
    public String bookEditDo(@RequestParam(value = "pubstr") String pubstr, Book book, RedirectAttributes redirectAttributes) {
        book.setPubdate(getDate(pubstr));
        if (bookService.editBook(book)) {
            redirectAttributes.addFlashAttribute("succ", "图书修改成功");
        } else {
            redirectAttributes.addFlashAttribute("error", "图书修改失败");
        }
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/book_recommend_flag.html")
    /**
     * 设置或取消图书推荐标记。
     */
    public String updateRecommendFlag(@RequestParam("bookId") long bookId,
                                      @RequestParam("enabled") int enabled,
                                      RedirectAttributes redirectAttributes) {
        if (bookService.updateRecommendFlag(bookId, enabled == 1)) {
            redirectAttributes.addFlashAttribute("succ", enabled == 1 ? "已加入首页推荐" : "已取消首页推荐");
        } else {
            redirectAttributes.addFlashAttribute("error", "推荐标记更新失败");
        }
        return "redirect:/admin_books.html";
    }

    @RequestMapping("/admin_book_detail.html")
    /**
     * 根据图书编号加载管理员端图书详情页面。
     */
    public ModelAndView adminBookDetail(HttpServletRequest request) {
        long bookId = Long.parseLong(request.getParameter("bookId"));
        Book book = bookService.getBook(bookId);
        ModelAndView modelAndView = new ModelAndView("admin_book_detail");
        modelAndView.addObject("detail", book);
        return modelAndView;
    }

    @RequestMapping("/reader_book_detail.html")
    /**
     * 根据图书编号加载读者端图书详情页面。
     */
    public ModelAndView readerBookDetail(HttpServletRequest request) {
        long bookId = Long.parseLong(request.getParameter("bookId"));
        Book book = bookService.getBook(bookId);
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        if (readerCard == null) {
            return new ModelAndView("redirect:/login.html");
        }
        ModelAndView modelAndView = new ModelAndView("reader_book_detail");
        modelAndView.addObject("detail", book);
        modelAndView.addObject("favorite", favoriteService.isFavorite(readerCard.getReaderId(), bookId));
        modelAndView.addObject("reviews", reviewService.listVisibleByBook(bookId));
        modelAndView.addObject("myReview", reviewService.getByReaderAndBook(readerCard.getReaderId(), bookId));
        modelAndView.addObject("averageRating", reviewService.getAverageRating(bookId));
        modelAndView.addObject("ratingCount", reviewService.getRatingCount(bookId));
        behaviorService.record(readerCard.getReaderId(), bookId, BehaviorService.VIEW, null);
        return modelAndView;
    }

    @RequestMapping("/admin_header.html")
    /**
     * 返回管理员端头部导航页面。
     */
    public ModelAndView admin_header() {
        return new ModelAndView("admin_header");
    }

    @RequestMapping("/reader_header.html")
    /**
     * 返回读者端头部导航页面。
     */
    public ModelAndView reader_header() {
        return new ModelAndView("reader_header");
    }

    @RequestMapping("/reader_books.html")
    /**
     * 加载读者端图书列表并标记当前已借未还图书。
     * 支持 mode=reserve 参数，在页面上切换为"预约"上下文（标题/操作列/提示）。
     */
    public ModelAndView readerBooks(HttpServletRequest request,
                                    @RequestParam(value = "mode", required = false) String mode) {
        ArrayList<Book> books = bookService.getAllBooks();
        ModelAndView modelAndView = new ModelAndView("reader_books");
        modelAndView.addObject("books", books);
        if ("reserve".equals(mode)) {
            modelAndView.addObject("mode", "reserve");
        }
        appendMyLendList(modelAndView, request);
        return modelAndView;
    }

    /**
     * 统计当前读者未归还图书并写入页面模型。
     */
    private void appendMyLendList(ModelAndView modelAndView, HttpServletRequest request) {
        ReaderCard readerCard = (ReaderCard) request.getSession().getAttribute("readercard");
        ArrayList<Long> myLendList = new ArrayList<>();
        java.util.Map<Long, Long> myActiveLends = new java.util.HashMap<>();
        if (readerCard != null) {
            ArrayList<Lend> myAllLendList = lendService.myLendList(readerCard.getReaderId());
            for (Lend lend : myAllLendList) {
                if (lend.getBackDate() == null) {
                    myLendList.add(lend.getBookId());
                    if (!myActiveLends.containsKey(lend.getBookId())) {
                        myActiveLends.put(lend.getBookId(), lend.getSer_num());
                    }
                }
            }
        }
        modelAndView.addObject("myLendList", myLendList);
        modelAndView.addObject("myActiveLends", myActiveLends);
        modelAndView.addObject("favoriteBookMap", readerCard == null
                ? new java.util.HashMap<Long, Boolean>()
                : favoriteService.favoriteBookMap(readerCard.getReaderId()));
    }

    private boolean hasSearchCondition(Integer classId, String author, String bookName) {
        return classId != null || !safeText(author).isEmpty() || !safeText(bookName).isEmpty();
    }

    private String safeText(String value) {
        return value == null ? "" : value.trim();
    }
}
