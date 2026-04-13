package com.library.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import javax.annotation.PostConstruct;
import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

@Service
public class SchemaNormalizeService {

    @Autowired
    private DataSource dataSource;

    @PostConstruct
    public void normalize() {
        try (Connection connection = dataSource.getConnection();
             Statement statement = connection.createStatement()) {
            normalizeReaderInfo(statement);
            normalizeRegisterQualification(statement);
        } catch (SQLException e) {
            System.err.println("Schema normalize skipped: " + e.getMessage());
        }
    }

    private void normalizeReaderInfo(Statement statement) throws SQLException {
        boolean hasReaderType = hasColumn(statement, "reader_info", "reader_type");
        if (!hasReaderType) {
            statement.executeUpdate("ALTER TABLE reader_info ADD COLUMN reader_type VARCHAR(10) NOT NULL DEFAULT '学生' AFTER sex");
        }

        boolean hasReaderNo = hasColumn(statement, "reader_info", "reader_no");
        boolean hasPhone = hasColumn(statement, "reader_info", "phone");

        if (!hasReaderNo) {
            statement.executeUpdate("ALTER TABLE reader_info ADD COLUMN reader_no VARCHAR(16) NULL AFTER address");
        }

        if (hasPhone) {
            statement.executeUpdate(
                    "UPDATE reader_info SET reader_no = phone " +
                            "WHERE (reader_no IS NULL OR TRIM(reader_no) = '') AND phone IS NOT NULL AND TRIM(phone) <> ''"
            );
        }

        statement.executeUpdate("UPDATE reader_info SET reader_type = '学生' WHERE reader_type IS NULL OR TRIM(reader_type) = ''");
        statement.executeUpdate(
                "UPDATE reader_info " +
                        "SET reader_no = CONCAT(CASE WHEN reader_type = '老师' OR reader_type LIKE '%师%' THEN '1' ELSE '0' END, LPAD(MOD(reader_id, 10000000), 7, '0')) " +
                        "WHERE reader_no IS NULL " +
                        "OR TRIM(reader_no) = '' " +
                        "OR reader_no NOT REGEXP '^[01][0-9]{7}$' " +
                        "OR ((reader_type = '老师' OR reader_type LIKE '%师%') AND reader_no NOT REGEXP '^1[0-9]{7}$') " +
                        "OR (NOT (reader_type = '老师' OR reader_type LIKE '%师%') AND reader_no NOT REGEXP '^0[0-9]{7}$')"
        );

        statement.executeUpdate("ALTER TABLE reader_info MODIFY COLUMN reader_no VARCHAR(16) NOT NULL");

        if (hasPhone) {
            statement.executeUpdate("ALTER TABLE reader_info DROP COLUMN phone");
        }
    }

    private void normalizeRegisterQualification(Statement statement) throws SQLException {
        boolean hasReaderNo = hasColumn(statement, "register_qualification", "reader_no");
        boolean hasPhone = hasColumn(statement, "register_qualification", "phone");
        boolean hasReaderType = hasColumn(statement, "register_qualification", "reader_type");
        boolean hasCreateTime = hasColumn(statement, "register_qualification", "create_time");

        if (!hasReaderNo) {
            statement.executeUpdate("ALTER TABLE register_qualification ADD COLUMN reader_no VARCHAR(16) NULL AFTER name");
        }
        if (!hasReaderType) {
            statement.executeUpdate("ALTER TABLE register_qualification ADD COLUMN reader_type VARCHAR(10) NOT NULL DEFAULT '学生' AFTER reader_no");
        }

        if (hasPhone) {
            statement.executeUpdate(
                    "UPDATE register_qualification SET reader_no = phone " +
                            "WHERE (reader_no IS NULL OR TRIM(reader_no) = '') AND phone IS NOT NULL AND TRIM(phone) <> ''"
            );
        }

        statement.executeUpdate("UPDATE register_qualification SET reader_type = '学生' WHERE reader_type IS NULL OR TRIM(reader_type) = ''");
        statement.executeUpdate(
                "UPDATE register_qualification " +
                        "SET reader_no = CONCAT(CASE WHEN reader_type = '老师' OR reader_type LIKE '%师%' THEN '1' ELSE '0' END, LPAD(MOD(id, 10000000), 7, '0')) " +
                        "WHERE reader_no IS NULL " +
                        "OR TRIM(reader_no) = '' " +
                        "OR reader_no NOT REGEXP '^[01][0-9]{7}$' " +
                        "OR ((reader_type = '老师' OR reader_type LIKE '%师%') AND reader_no NOT REGEXP '^1[0-9]{7}$') " +
                        "OR (NOT (reader_type = '老师' OR reader_type LIKE '%师%') AND reader_no NOT REGEXP '^0[0-9]{7}$')"
        );

        statement.executeUpdate("ALTER TABLE register_qualification MODIFY COLUMN reader_no VARCHAR(16) NOT NULL");

        if (hasPhone) {
            statement.executeUpdate("ALTER TABLE register_qualification DROP COLUMN phone");
        }
        if (hasCreateTime) {
            statement.executeUpdate("ALTER TABLE register_qualification DROP COLUMN create_time");
        }
    }

    private boolean hasColumn(Statement statement, String table, String column) throws SQLException {
        String sql = "SHOW COLUMNS FROM " + table + " LIKE '" + column + "'";
        try (ResultSet rs = statement.executeQuery(sql)) {
            return rs.next();
        }
    }
}
