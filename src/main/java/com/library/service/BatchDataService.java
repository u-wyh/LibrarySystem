package com.library.service;

import com.library.bean.Book;
import com.library.bean.Lend;
import com.library.bean.ReaderInfo;
import com.library.bean.RegisterQualification;
import org.apache.poi.ss.usermodel.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.*;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

@Service
public class BatchDataService {

    private static final String[] DATE_PATTERNS = new String[]{"yyyy-MM-dd", "yyyy/MM/dd", "yyyy.MM.dd"};

    @Autowired
    private BookService bookService;

    @Autowired
    private ReaderInfoService readerInfoService;

    @Autowired
    private ReaderCardService readerCardService;

    @Autowired
    private LendService lendService;

    @Autowired
    private RegisterQualificationService registerQualificationService;

    public ImportReport importBooks(MultipartFile file) {
        ImportReport report = new ImportReport();
        if (file == null || file.isEmpty()) {
            report.addError("未选择文件");
            return report;
        }
        try {
            List<List<String>> rows = readRows(file);
            int start = startsWithHeader(rows, "name", "书名") ? 1 : 0;
            for (int i = start; i < rows.size(); i++) {
                report.setTotal(report.getTotal() + 1);
                List<String> row = rows.get(i);
                try {
                    Book book = toBook(row);
                    if (bookService.addBook(book)) {
                        report.setSuccess(report.getSuccess() + 1);
                    } else {
                        report.addError("第" + (i + 1) + "行导入失败");
                    }
                } catch (Exception e) {
                    report.addError("第" + (i + 1) + "行格式错误: " + e.getMessage());
                }
            }
        } catch (Exception e) {
            report.addError("文件解析失败: " + e.getMessage());
        }
        return report;
    }

    public ImportReport importReaders(MultipartFile file) {
        ImportReport report = new ImportReport();
        if (file == null || file.isEmpty()) {
            report.addError("未选择文件");
            return report;
        }
        try {
            List<List<String>> rows = readRows(file);
            int start = startsWithHeader(rows, "name", "姓名") ? 1 : 0;
            for (int i = start; i < rows.size(); i++) {
                report.setTotal(report.getTotal() + 1);
                List<String> row = rows.get(i);
                try {
                    ReaderInfo readerInfo = toReaderInfo(row);
                    String password = row.size() >= 7 ? getCell(row, 6) : getCell(row, 5);
                    if (password == null || password.trim().isEmpty()) {
                        password = "123456";
                    }
                    long readerId = readerInfoService.addReaderInfo(readerInfo);
                    if (readerId <= 0) {
                        report.addError("第" + (i + 1) + "行读者信息写入失败");
                        continue;
                    }
                    readerInfo.setReaderId(readerId);
                    boolean ok = readerCardService.addReaderCard(readerInfo, password);
                    if (!ok) {
                        readerInfoService.deleteReaderInfo(readerId);
                        report.addError("第" + (i + 1) + "行账号创建失败");
                        continue;
                    }
                    report.setSuccess(report.getSuccess() + 1);
                } catch (Exception e) {
                    report.addError("第" + (i + 1) + "行格式错误: " + e.getMessage());
                }
            }
        } catch (Exception e) {
            report.addError("文件解析失败: " + e.getMessage());
        }
        return report;
    }

    public void exportLendCsv(OutputStream outputStream) throws IOException {
        List<Lend> list = lendService.lendList();
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        Writer writer = new BufferedWriter(new OutputStreamWriter(outputStream, StandardCharsets.UTF_8));
        writer.write('\ufeff');
        writer.write("ser_num,book_id,reader_id,lend_date,back_date,status\n");
        for (Lend lend : list) {
            String status = lend.getBackDate() == null ? "UNRETURNED" : "RETURNED";
            writer.write(csv(lend.getSer_num()));
            writer.write(",");
            writer.write(csv(lend.getBookId()));
            writer.write(",");
            writer.write(csv(lend.getReaderId()));
            writer.write(",");
            writer.write(csv(formatDate(lend.getLendDate(), sdf)));
            writer.write(",");
            writer.write(csv(formatDate(lend.getBackDate(), sdf)));
            writer.write(",");
            writer.write(csv(status));
            writer.write("\n");
        }
        writer.flush();
    }

    public ImportReport importQualifications(MultipartFile file) {
        ImportReport report = new ImportReport();
        if (file == null || file.isEmpty()) {
            report.addError("未选择文件");
            return report;
        }
        try {
            List<List<String>> rows = readRows(file);
            int start = startsWithHeader(rows, "name", "姓名") ? 1 : 0;
            for (int i = start; i < rows.size(); i++) {
                report.setTotal(report.getTotal() + 1);
                List<String> row = rows.get(i);
                try {
                    String name = getCell(row, 0);
                    String readerNo = getCell(row, 1);
                    String readerType = normalizeReaderType(row.size() >= 4 ? getCell(row, 2) : "学生");
                    String statusText = row.size() >= 4 ? getCell(row, 3) : getCell(row, 2);
                    if (isBlank(name) || isBlank(readerNo)) {
                        throw new IllegalArgumentException("name/readerNo不能为空");
                    }
                    if (!isValidReaderNo(readerNo.trim(), readerType)) {
                        throw new IllegalArgumentException("学号/工号格式错误：学生0开头8位，老师1开头8位");
                    }
                    int status = parseInt(statusText, 0);
                    if (status != 0 && status != 1) {
                        status = 0;
                    }
                    RegisterQualification existing = registerQualificationService.findByNameAndReaderNo(name, readerNo);
                    if (existing == null) {
                        RegisterQualification q = new RegisterQualification();
                        q.setName(name.trim());
                        q.setReaderNo(readerNo.trim());
                        q.setReaderType(readerType);
                        q.setStatus(status);
                        if (registerQualificationService.addQualification(q)) {
                            report.setSuccess(report.getSuccess() + 1);
                        } else {
                            report.addError("第" + (i + 1) + "行添加失败");
                        }
                    } else {
                        boolean ok = status == 1
                                ? registerQualificationService.markAsRegistered(existing.getId())
                                : registerQualificationService.markAsUnused(existing.getId());
                        if (ok) {
                            report.setSuccess(report.getSuccess() + 1);
                        } else {
                            report.addError("第" + (i + 1) + "行更新失败");
                        }
                    }
                } catch (Exception e) {
                    report.addError("第" + (i + 1) + "行格式错误: " + e.getMessage());
                }
            }
        } catch (Exception e) {
            report.addError("文件解析失败: " + e.getMessage());
        }
        return report;
    }

    public void exportQualificationCsv(OutputStream outputStream) throws IOException {
        List<RegisterQualification> list = registerQualificationService.getAllQualifications();
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        Writer writer = new BufferedWriter(new OutputStreamWriter(outputStream, StandardCharsets.UTF_8));
        writer.write('\ufeff');
        writer.write("id,name,reader_no,reader_type,status,status_text\n");
        for (RegisterQualification item : list) {
            writer.write(csv(item.getId()));
            writer.write(",");
            writer.write(csv(item.getName()));
            writer.write(",");
            writer.write(csv(item.getReaderNo()));
            writer.write(",");
            writer.write(csv(item.getReaderType()));
            writer.write(",");
            writer.write(csv(item.getStatus()));
            writer.write(",");
            writer.write(csv(item.getStatus() == 0 ? "AVAILABLE" : "USED"));
            writer.write("\n");
        }
        writer.flush();
    }

    private String formatDate(Date date, SimpleDateFormat sdf) {
        if (date == null) {
            return "";
        }
        return sdf.format(date);
    }

    private String csv(Object value) {
        String str = value == null ? "" : String.valueOf(value);
        str = str.replace("\"", "\"\"");
        return "\"" + str + "\"";
    }

    private Book toBook(List<String> row) throws ParseException {
        String name = getCell(row, 0);
        String author = getCell(row, 1);
        String publish = getCell(row, 2);
        String isbn = getCell(row, 3);
        String introduction = getCell(row, 4);
        String language = getCell(row, 5);
        String price = getCell(row, 6);
        String pubDate = getCell(row, 7);
        String classId = getCell(row, 8);
        String number = getCell(row, 9);

        if (isBlank(name) || isBlank(author) || isBlank(isbn)) {
            throw new IllegalArgumentException("name/author/isbn不能为空");
        }

        Book book = new Book();
        book.setName(name);
        book.setAuthor(author);
        book.setPublish(emptyToDefault(publish, "未知出版社"));
        book.setIsbn(isbn);
        book.setIntroduction(emptyToDefault(introduction, ""));
        book.setLanguage(emptyToDefault(language, "中文"));
        book.setPrice(parseBigDecimal(price, BigDecimal.ZERO));
        book.setPubdate(parseDate(pubDate, new Date()));
        book.setClassId(parseInt(classId, 0));
        book.setNumber(parseInt(number, 1));
        return book;
    }

    private ReaderInfo toReaderInfo(List<String> row) throws ParseException {
        String name = getCell(row, 0);
        String sex = getCell(row, 1);
        String birth = getCell(row, 2);
        String address = getCell(row, 3);
        String readerNo = getCell(row, 4);
        String readerType = row.size() >= 7 ? getCell(row, 5) : "学生";
        if (isBlank(name) || isBlank(sex) || isBlank(readerNo)) {
            throw new IllegalArgumentException("name/sex/readerNo不能为空");
        }
        ReaderInfo readerInfo = new ReaderInfo();
        readerInfo.setName(name);
        readerInfo.setSex(sex);
        readerInfo.setBirth(parseDate(birth, new Date()));
        readerInfo.setAddress(emptyToDefault(address, "未知地址"));
        readerInfo.setReaderNo(readerNo);
        readerInfo.setReaderType(emptyToDefault(readerType, "学生"));
        return readerInfo;
    }

    private String normalizeReaderType(String readerType) {
        if (isBlank(readerType)) {
            return "学生";
        }
        String t = readerType.trim();
        if ("老师".equals(t) || "鑰佸笀".equals(t)) {
            return "老师";
        }
        return "学生";
    }

    private boolean isValidReaderNo(String readerNo, String readerType) {
        if (isBlank(readerNo)) {
            return false;
        }
        String no = readerNo.trim();
        if ("老师".equals(readerType)) {
            return no.matches("^1\\d{7}$");
        }
        return no.matches("^0\\d{7}$");
    }

    private Date parseDate(String text, Date defaultValue) throws ParseException {
        if (isBlank(text)) {
            return defaultValue;
        }
        String trim = text.trim();
        for (String pattern : DATE_PATTERNS) {
            try {
                return new SimpleDateFormat(pattern).parse(trim);
            } catch (ParseException ignore) {
            }
        }
        throw new ParseException("日期格式需为yyyy-MM-dd", 0);
    }

    private BigDecimal parseBigDecimal(String text, BigDecimal defaultValue) {
        if (isBlank(text)) {
            return defaultValue;
        }
        return new BigDecimal(text.trim());
    }

    private int parseInt(String text, int defaultValue) {
        if (isBlank(text)) {
            return defaultValue;
        }
        return Integer.parseInt(text.trim());
    }

    private String emptyToDefault(String text, String defaultValue) {
        return isBlank(text) ? defaultValue : text.trim();
    }

    private boolean isBlank(String text) {
        return text == null || text.trim().isEmpty();
    }

    private String getCell(List<String> row, int index) {
        if (index >= row.size()) {
            return "";
        }
        return row.get(index);
    }

    private boolean startsWithHeader(List<List<String>> rows, String englishHeader, String chineseHeader) {
        if (rows.isEmpty() || rows.get(0).isEmpty()) {
            return false;
        }
        String first = rows.get(0).get(0);
        if (first == null) {
            return false;
        }
        String lower = first.trim().toLowerCase();
        return lower.equals(englishHeader) || first.trim().equals(chineseHeader);
    }

    private List<List<String>> readRows(MultipartFile file) throws IOException {
        String filename = file.getOriginalFilename();
        if (filename == null) {
            throw new IOException("文件名为空");
        }
        String lower = filename.toLowerCase();
        if (lower.endsWith(".csv")) {
            return readCsv(file.getInputStream());
        }
        if (lower.endsWith(".xls") || lower.endsWith(".xlsx")) {
            return readExcel(file.getInputStream());
        }
        throw new IOException("仅支持csv/xls/xlsx");
    }

    private List<List<String>> readCsv(InputStream inputStream) throws IOException {
        List<List<String>> rows = new ArrayList<>();
        BufferedReader reader = new BufferedReader(new InputStreamReader(inputStream, StandardCharsets.UTF_8));
        String line;
        while ((line = reader.readLine()) != null) {
            if (line.startsWith("\ufeff")) {
                line = line.substring(1);
            }
            List<String> cols = parseCsvLine(line);
            if (!isRowEmpty(cols)) {
                rows.add(cols);
            }
        }
        return rows;
    }

    private List<List<String>> readExcel(InputStream inputStream) throws IOException {
        List<List<String>> rows = new ArrayList<>();
        try (Workbook workbook = WorkbookFactory.create(inputStream)) {
            DataFormatter formatter = new DataFormatter();
            Sheet sheet = workbook.getSheetAt(0);
            int firstRowNum = sheet.getFirstRowNum();
            int lastRowNum = sheet.getLastRowNum();
            for (int i = firstRowNum; i <= lastRowNum; i++) {
                Row row = sheet.getRow(i);
                if (row == null) {
                    continue;
                }
                List<String> cols = new ArrayList<>();
                short lastCellNum = row.getLastCellNum();
                if (lastCellNum < 0) {
                    continue;
                }
                for (int j = 0; j < lastCellNum; j++) {
                    Cell cell = row.getCell(j, Row.MissingCellPolicy.CREATE_NULL_AS_BLANK);
                    cols.add(formatter.formatCellValue(cell).trim());
                }
                if (!isRowEmpty(cols)) {
                    rows.add(cols);
                }
            }
        } catch (Exception e) {
            throw new IOException("Excel读取失败: " + e.getMessage(), e);
        }
        return rows;
    }

    private boolean isRowEmpty(List<String> cols) {
        for (String col : cols) {
            if (!isBlank(col)) {
                return false;
            }
        }
        return true;
    }

    private List<String> parseCsvLine(String line) {
        List<String> result = new ArrayList<>();
        if (line == null) {
            return result;
        }
        StringBuilder current = new StringBuilder();
        boolean inQuotes = false;
        for (int i = 0; i < line.length(); i++) {
            char c = line.charAt(i);
            if (c == '"') {
                if (inQuotes && i + 1 < line.length() && line.charAt(i + 1) == '"') {
                    current.append('"');
                    i++;
                } else {
                    inQuotes = !inQuotes;
                }
            } else if (c == ',' && !inQuotes) {
                result.add(current.toString().trim());
                current.setLength(0);
            } else {
                current.append(c);
            }
        }
        result.add(current.toString().trim());
        return result;
    }

    public static class ImportReport {
        private int total;
        private int success;
        private final List<String> errors = new ArrayList<>();

        public int getTotal() {
            return total;
        }

        public void setTotal(int total) {
            this.total = total;
        }

        public int getSuccess() {
            return success;
        }

        public void setSuccess(int success) {
            this.success = success;
        }

        public int getFail() {
            return errors.size();
        }

        public List<String> getErrors() {
            return errors;
        }

        public void addError(String error) {
            this.errors.add(error);
        }
    }
}
