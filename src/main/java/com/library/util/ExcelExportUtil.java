/**
 * 作用：通用 Excel 导出工具，基于 Apache POI。
 * 使用方法：构造 ExcelExportUtil，调用 addHeader + addRow，最后 write(response, fileName)。
 */
package com.library.util;

import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;

import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

public class ExcelExportUtil {

    private final SXSSFWorkbook workbook;
    private final Sheet sheet;
    private int rowIndex = 0;
    private final CellStyle headerStyle;
    private final CellStyle bodyStyle;

    public ExcelExportUtil(String sheetName) {
        this.workbook = new SXSSFWorkbook(100);
        this.sheet = workbook.createSheet(sheetName == null ? "Sheet1" : sheetName);

        Font headerFont = workbook.createFont();
        headerFont.setBold(true);
        headerFont.setColor(IndexedColors.WHITE.getIndex());

        this.headerStyle = workbook.createCellStyle();
        this.headerStyle.setFont(headerFont);
        this.headerStyle.setFillForegroundColor(IndexedColors.GREY_50_PERCENT.getIndex());
        this.headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
        this.headerStyle.setAlignment(HorizontalAlignment.CENTER);
        addBorder(this.headerStyle);

        this.bodyStyle = workbook.createCellStyle();
        this.bodyStyle.setAlignment(HorizontalAlignment.LEFT);
        this.bodyStyle.setVerticalAlignment(org.apache.poi.ss.usermodel.VerticalAlignment.CENTER);
        addBorder(this.bodyStyle);
    }

    private void addBorder(CellStyle style) {
        style.setBorderBottom(BorderStyle.THIN);
        style.setBorderTop(BorderStyle.THIN);
        style.setBorderLeft(BorderStyle.THIN);
        style.setBorderRight(BorderStyle.THIN);
    }

    public void addHeader(String[] headers) {
        Row row = sheet.createRow(rowIndex++);
        for (int i = 0; i < headers.length; i++) {
            Cell cell = row.createCell(i);
            cell.setCellValue(headers[i]);
            cell.setCellStyle(headerStyle);
            sheet.setColumnWidth(i, Math.max(headers[i].length() * 3, 12) * 256);
        }
    }

    public void addRow(Object[] values) {
        Row row = sheet.createRow(rowIndex++);
        for (int i = 0; i < values.length; i++) {
            Cell cell = row.createCell(i);
            Object v = values[i];
            if (v == null) {
                cell.setCellValue("");
            } else if (v instanceof Number) {
                cell.setCellValue(((Number) v).doubleValue());
            } else {
                cell.setCellValue(v.toString());
            }
            cell.setCellStyle(bodyStyle);
        }
    }

    public void addRows(List<Object[]> rows) {
        if (rows == null) return;
        for (Object[] row : rows) {
            addRow(row);
        }
    }

    public void write(HttpServletResponse response, String fileName) throws IOException {
        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setCharacterEncoding("UTF-8");
        String encoded = URLEncoder.encode(fileName, StandardCharsets.UTF_8.name()).replace("\\+", "%20");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + encoded + "\"; filename*=UTF-8''" + encoded);
        try (OutputStream os = response.getOutputStream()) {
            workbook.write(os);
            os.flush();
        } finally {
            workbook.dispose();
        }
    }

    public Workbook getWorkbook() {
        return workbook;
    }
}
