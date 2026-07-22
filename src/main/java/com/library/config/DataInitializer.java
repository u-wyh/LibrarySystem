/**
 * 作用：应用启动时自动执行 enriched_books.sql，将爬虫补充的图书数据导入数据库。
 * 所有 INSERT 语句均带 WHERE NOT EXISTS 保护，重复执行不会产生重复数据。
 */
package com.library.config;

import org.apache.commons.dbcp.BasicDataSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import javax.annotation.PostConstruct;
import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.sql.Connection;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

@Component
public class DataInitializer {

    @Autowired
    private BasicDataSource dataSource;

    @PostConstruct
    public void init() {
        // 要执行的 SQL 文件（按顺序）
        String[] sqlFiles = {
                "sql/enriched_books.sql",
                "sql/ai_permission.sql",
        };

        for (String file : sqlFiles) {
            executeSqlFile(file);
        }
    }

    private void executeSqlFile(String classpathFile) {
        System.out.println("[DataInitializer] 开始执行: " + classpathFile);

        List<String> statements = new ArrayList<>();
        try (InputStream is = getClass().getClassLoader().getResourceAsStream(classpathFile)) {
            if (is == null) {
                System.out.println("[DataInitializer] 文件不存在，跳过: " + classpathFile);
                return;
            }

            BufferedReader reader = new BufferedReader(new InputStreamReader(is, "UTF-8"));
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                // 跳过注释行和空行
                String trimmed = line.trim();
                if (trimmed.isEmpty() || trimmed.startsWith("--") || trimmed.startsWith("#")) {
                    continue;
                }
                sb.append(line).append(" ");
                if (trimmed.endsWith(";")) {
                    statements.add(sb.toString().trim());
                    sb = new StringBuilder();
                }
            }

            if (sb.length() > 0) {
                String last = sb.toString().trim();
                if (!last.isEmpty() && !"--".equals(last.substring(0, Math.min(2, last.length())))) {
                    statements.add(last);
                }
            }
        } catch (Exception e) {
            System.err.println("[DataInitializer] 读取文件失败: " + classpathFile + " - " + e.getMessage());
            return;
        }

        if (statements.isEmpty()) {
            System.out.println("[DataInitializer] 无可执行的 SQL 语句: " + classpathFile);
            return;
        }

        System.out.println("[DataInitializer] 共 " + statements.size() + " 条 SQL 语句待执行");

        int success = 0;
        int fail = 0;

        try (Connection conn = dataSource.getConnection();
             Statement stmt = conn.createStatement()) {

            for (String sql : statements) {
                // 过滤 SET 语句
                if (sql.toUpperCase().startsWith("SET ")) {
                    success++;
                    continue;
                }
                try {
                    stmt.execute(sql);
                    success++;
                } catch (Exception e) {
                    // INSERT ... WHERE NOT EXISTS 大部分错误是重复数据，忽略
                    System.err.println("[DataInitializer] 语句执行失败 (忽略): " + e.getMessage());
                    System.err.println("  SQL: " + sql.substring(0, Math.min(80, sql.length())) + "...");
                    fail++;
                }
            }
        } catch (Exception e) {
            System.err.println("[DataInitializer] 数据库连接失败: " + e.getMessage());
        }

        System.out.println("[DataInitializer] 执行完成: " + classpathFile
                + " (成功=" + success + ", 失败=" + fail + ")");
    }
}
