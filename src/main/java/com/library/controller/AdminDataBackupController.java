/**
 * 作用：系统管理员 - 数据备份与恢复 Controller
 * 路由：/admin_data_backup.html(列表) / admin_data_backup_do.html(执行备份)
 *       /admin_data_restore_do.html(恢复) / admin_data_backup_download.html(下载)
 * 实现：调用 gs_dump(优先)/ gsql 命令行工具
 */
package com.library.controller;

import com.library.bean.Admin;
import com.library.service.SystemLogService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import javax.annotation.PostConstruct;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

@Controller
public class AdminDataBackupController {

    @Value("${jdbc.url}")
    private String jdbcUrl;

    @Value("${jdbc.username}")
    private String dbUser;

    @Value("${jdbc.password}")
    private String dbPassword;

    @Autowired
    private SystemLogService systemLogService;

    /** 备份文件存放目录,优先 ${catalina.base}/webapps/backups,否则 ./backups */
    private Path backupDir;

    /** 文件名安全规则:library_yyyyMMdd_HHmmss.sql */
    private static final Pattern FILENAME_PATTERN =
            Pattern.compile("^library_\\d{8}_\\d{6}\\.sql$");

    /** 单次最多展示的备份文件数 */
    private static final int MAX_FILES = 20;

    @PostConstruct
    public void init() {
        String catalinaBase = System.getProperty("catalina.base");
        if (catalinaBase == null || catalinaBase.isEmpty()) {
            catalinaBase = System.getProperty("catalina.home");
        }
        if (catalinaBase == null || catalinaBase.isEmpty()) {
            catalinaBase = System.getProperty("user.dir");
        }
        backupDir = initBackupDir(Paths.get(catalinaBase, "webapps", "backups"), Paths.get(catalinaBase, "backups"));
    }

    /**
     * 备份首页
     */
    @RequestMapping(value = "/admin_data_backup.html", method = RequestMethod.GET)
    public ModelAndView backupPage() {
        ModelAndView mv = new ModelAndView("admin_data_backup");
        mv.addObject("backupFiles", listBackupFiles());
        mv.addObject("lastBackupTime", resolveLastBackupTime());
        mv.addObject("backupDir", backupDir.toString());
        return mv;
    }

    /**
     * 执行备份
     */
    @RequestMapping(value = "/admin_data_backup_do.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> doBackup(HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        String filename = "library_" + timestamp + ".sql";
        File outFile = backupDir.resolve(filename).toFile();

        DbConn conn = parseJdbcUrl();
        if (conn == null) {
            return failWithLog(res, "无法解析 JDBC URL: " + jdbcUrl, "BACKUP_FAIL", "解析 JDBC URL 失败", request);
        }

        // 优先尝试 gs_dump,失败再退到 pg_dump(openGauss 兼容)
        ExecResult r = tryDumpCommand("gs_dump", conn, outFile);
        if (!r.success) {
            System.out.println("[AdminDataBackupController] gs_dump 失败,尝试 pg_dump: " + r.errorMsg);
            r = tryDumpCommand("pg_dump", conn, outFile);
        }

        Admin admin = currentAdmin(request);
        if (r.success && outFile.exists() && outFile.length() > 0) {
            systemLogService.recordLog("BACKUP", "ADMIN",
                    admin == null ? null : admin.getAdminId(),
                    admin == null ? "system" : admin.getUsername(),
                    "数据库备份成功 " + filename, "FILE", null,
                    "size=" + outFile.length(), request);
            res.put("stateCode", 1);
            res.put("msg", "备份成功: " + filename);
            res.put("filename", filename);
        } else {
            String err = (r.errorMsg == null || r.errorMsg.isEmpty()) ? "备份文件未生成" : r.errorMsg;
            systemLogService.recordFail("BACKUP", "ADMIN",
                    admin == null ? null : admin.getAdminId(),
                    admin == null ? "system" : admin.getUsername(),
                    "数据库备份失败", err, request);
            res.put("stateCode", 0);
            res.put("msg", "备份失败: " + err);
        }
        return res;
    }

    /**
     * 执行恢复
     */
    @RequestMapping(value = "/admin_data_restore_do.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> doRestore(@RequestParam("filename") String filename, HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        if (filename == null || !FILENAME_PATTERN.matcher(filename).matches()) {
            res.put("stateCode", 0);
            res.put("msg", "非法的备份文件名");
            return res;
        }
        File file = backupDir.resolve(filename).toFile();
        if (!file.exists() || !file.isFile()) {
            res.put("stateCode", 0);
            res.put("msg", "备份文件不存在");
            return res;
        }

        DbConn conn = parseJdbcUrl();
        if (conn == null) {
            res.put("stateCode", 0);
            res.put("msg", "无法解析 JDBC URL");
            return res;
        }

        ExecResult r = tryRestoreCommand("gsql", conn, file);
        if (!r.success) {
            ExecResult fallback = tryRestoreCommand("psql", conn, file);
            if (fallback.success || r.errorMsg == null || r.errorMsg.trim().isEmpty()) {
                r = fallback;
            }
        }

        Admin admin = currentAdmin(request);
        if (r.success) {
            systemLogService.recordLog("BACKUP", "ADMIN",
                    admin == null ? null : admin.getAdminId(),
                    admin == null ? "system" : admin.getUsername(),
                    "数据库恢复成功 " + filename, "FILE", null, null, request);
            res.put("stateCode", 1);
            res.put("msg", "恢复成功");
        } else {
            systemLogService.recordFail("BACKUP", "ADMIN",
                    admin == null ? null : admin.getAdminId(),
                    admin == null ? "system" : admin.getUsername(),
                    "数据库恢复失败 " + filename, r.errorMsg, request);
            res.put("stateCode", 0);
            res.put("msg", "恢复失败: " + r.errorMsg);
        }
        return res;
    }

    /**
     * 下载备份文件
     */
    @RequestMapping(value = "/admin_data_backup_download.html", method = RequestMethod.GET)
    public void download(@RequestParam("filename") String filename,
                         HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (filename == null || !FILENAME_PATTERN.matcher(filename).matches()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "非法的备份文件名");
            return;
        }
        File file = backupDir.resolve(filename).toFile();
        if (!file.exists() || !file.isFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "备份文件不存在");
            return;
        }
        response.setContentType("application/octet-stream");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");
        response.setContentLengthLong(file.length());
        try (InputStream in = new FileInputStream(file); OutputStream out = response.getOutputStream()) {
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) {
                out.write(buf, 0, n);
            }
            out.flush();
        }
    }

    /**
     * 删除备份文件
     */
    @RequestMapping(value = "/admin_data_backup_delete.html", method = RequestMethod.POST)
    @ResponseBody
    public Map<String, Object> deleteBackup(@RequestParam("filename") String filename, HttpServletRequest request) {
        Map<String, Object> res = new HashMap<>();
        if (filename == null || !FILENAME_PATTERN.matcher(filename).matches()) {
            res.put("stateCode", 0);
            res.put("msg", "非法的备份文件名");
            return res;
        }
        File file = backupDir.resolve(filename).toFile();
        if (!file.exists() || !file.isFile()) {
            res.put("stateCode", 0);
            res.put("msg", "备份文件不存在");
            return res;
        }
        boolean ok = file.delete();
        Admin admin = currentAdmin(request);
        if (admin != null) {
            systemLogService.recordLog(ok ? "BACKUP" : "BACKUP_FAIL", "ADMIN",
                    admin.getAdminId(), admin.getUsername(),
                    ok ? "删除备份文件 " + filename : "删除备份文件失败 " + filename,
                    "FILE", null, null, request);
        }
        res.put("stateCode", ok ? 1 : 0);
        res.put("msg", ok ? "删除成功" : "删除失败");
        return res;
    }

    // ============= 内部工具 =============

    private Map<String, Object> failWithLog(Map<String, Object> res, String msg, String logType, String action, HttpServletRequest request) {
        Admin admin = currentAdmin(request);
        systemLogService.recordFail(logType, "ADMIN",
                admin == null ? null : admin.getAdminId(),
                admin == null ? "system" : admin.getUsername(),
                action, msg, request);
        res.put("stateCode", 0);
        res.put("msg", msg);
        return res;
    }

    private Admin currentAdmin(HttpServletRequest request) {
        if (request == null) return null;
        Object o = request.getSession().getAttribute("admin");
        return o instanceof Admin ? (Admin) o : null;
    }

    /**
     * 解析 jdbc:postgresql://host:port/dbname → DbConn
     */
    private DbConn parseJdbcUrl() {
        try {
            // jdbc:postgresql://127.0.0.1:7654/library_system
            String prefix = "jdbc:postgresql://";
            if (!jdbcUrl.startsWith(prefix)) return null;
            String rest = jdbcUrl.substring(prefix.length());
            int slash = rest.indexOf('/');
            if (slash < 0) return null;
            String hostPort = rest.substring(0, slash);
            String dbName = rest.substring(slash + 1);
            int colon = hostPort.indexOf(':');
            String host, port;
            if (colon < 0) {
                host = hostPort;
                port = "5432";
            } else {
                host = hostPort.substring(0, colon);
                port = hostPort.substring(colon + 1);
            }
            DbConn c = new DbConn();
            c.host = host;
            c.port = port;
            c.dbName = dbName;
            return c;
        } catch (Exception e) {
            return null;
        }
    }

    private ExecResult tryDumpCommand(String cmd, DbConn conn, File outFile) {
        ExecResult r = new ExecResult();
        try {
            String executable = resolveCommand(cmd);
            List<String> command = new ArrayList<>(Arrays.asList(
                    executable,
                    "-h", conn.host,
                    "-p", conn.port,
                    "-U", dbUser,
                    "-W", dbPassword,
                    "-c",
                    "-f", outFile.getAbsolutePath(),
                    "-w"
            ));
            if ("gs_dump".equals(cmd)) {
                command.add(conn.dbName);
            } else {
                command.add("-d");
                command.add(conn.dbName);
            }
            ProcessBuilder pb = new ProcessBuilder(command);
            // 避免命令行泄露密码,通过 PGPASSWORD 环境变量传递
            pb.environment().put("PGPASSWORD", dbPassword);
            // openGauss gs_dump 也认 PGPASSWORD
            pb.environment().put("GS_PASSWORD", dbPassword);
            addOpenGaussEnv(pb);
            pb.redirectErrorStream(true);
            Process p = pb.start();
            String output = readStream(p.getInputStream());
            int code = p.waitFor();
            if (code == 0) {
                r.success = true;
            } else {
                r.errorMsg = cmd + " exit=" + code + " " + (output.length() > 200 ? output.substring(0, 200) : output);
            }
        } catch (Exception e) {
            r.errorMsg = cmd + " 异常: " + e.getMessage();
        }
        return r;
    }

    private ExecResult tryRestoreCommand(String cmd, DbConn conn, File inFile) {
        ExecResult r = new ExecResult();
        try {
            String executable = resolveCommand(cmd);
            List<String> command = new ArrayList<>(Arrays.asList(
                    executable,
                    "-h", conn.host,
                    "-p", conn.port,
                    "-U", dbUser,
                    "-W", dbPassword,
                    "-d", conn.dbName,
                    "-f", inFile.getAbsolutePath()
            ));
            if (!"gsql".equals(cmd)) {
                command.add("-w");
            }
            ProcessBuilder pb = new ProcessBuilder(command);
            pb.environment().put("PGPASSWORD", dbPassword);
            pb.environment().put("GS_PASSWORD", dbPassword);
            addOpenGaussEnv(pb);
            pb.redirectErrorStream(true);
            Process p = pb.start();
            String output = readStream(p.getInputStream());
            int code = p.waitFor();
            if (code == 0) {
                r.success = true;
            } else {
                r.errorMsg = cmd + " exit=" + code + " " + (output.length() > 200 ? output.substring(0, 200) : output);
            }
        } catch (Exception e) {
            r.errorMsg = cmd + " 异常: " + e.getMessage();
        }
        return r;
    }

    private String resolveCommand(String cmd) {
        String openGaussPath = "/usr/opengauss/bin/" + cmd;
        if (new File(openGaussPath).canExecute()) {
            return openGaussPath;
        }
        return cmd;
    }

    private void addOpenGaussEnv(ProcessBuilder pb) {
        String libPath = pb.environment().get("LD_LIBRARY_PATH");
        if (libPath == null || libPath.isEmpty()) {
            pb.environment().put("LD_LIBRARY_PATH", "/usr/opengauss/lib");
        } else if (!libPath.contains("/usr/opengauss/lib")) {
            pb.environment().put("LD_LIBRARY_PATH", "/usr/opengauss/lib:" + libPath);
        }
    }

    private Path initBackupDir(Path preferred, Path webappsDir) {
        Path dir = tryCreateWritableDir(preferred);
        if (dir != null) {
            return dir;
        }

        dir = tryCreateWritableDir(webappsDir);
        if (dir != null) {
            return dir;
        }

        String tmp = System.getProperty("java.io.tmpdir", "/tmp");
        dir = tryCreateWritableDir(Paths.get(tmp, "library-backups"));
        if (dir != null) {
            return dir;
        }

        Path local = Paths.get(System.getProperty("user.dir", "."), "backups");
        dir = tryCreateWritableDir(local);
        if (dir != null) {
            return dir;
        }

        System.err.println("[AdminDataBackupController] 所有备份目录均不可写, 使用首选目录: " + preferred);
        return preferred;
    }

    private Path tryCreateWritableDir(Path dir) {
        try {
            Files.createDirectories(dir);
            if (Files.isDirectory(dir) && Files.isWritable(dir)) {
                return dir;
            }
            System.err.println("[AdminDataBackupController] 备份目录不可写: " + dir);
        } catch (IOException e) {
            System.err.println("[AdminDataBackupController] 无法创建备份目录: " + dir + " -> " + e.getMessage());
        }
        return null;
    }

    private String readStream(InputStream in) throws IOException {
        byte[] buf = new byte[4096];
        java.io.ByteArrayOutputStream baos = new java.io.ByteArrayOutputStream();
        int n;
        while ((n = in.read(buf)) > 0) {
            baos.write(buf, 0, n);
        }
        return baos.toString("UTF-8");
    }

    /**
     * 列出最近 MAX_FILES 个备份文件,按时间倒序
     */
    private List<Map<String, Object>> listBackupFiles() {
        List<Map<String, Object>> list = new ArrayList<>();
        File dir = backupDir.toFile();
        File[] files = dir.listFiles((d, name) -> FILENAME_PATTERN.matcher(name).matches());
        if (files == null) return list;
        Arrays.sort(files, Comparator.comparingLong(File::lastModified).reversed());
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        int count = 0;
        for (File f : files) {
            if (count++ >= MAX_FILES) break;
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("filename", f.getName());
            m.put("size", f.length());
            m.put("sizeReadable", humanReadableSize(f.length()));
            m.put("lastModified", sdf.format(new Date(f.lastModified())));
            m.put("lastModifiedMillis", f.lastModified());
            list.add(m);
        }
        return list;
    }

    private String resolveLastBackupTime() {
        File dir = backupDir.toFile();
        File[] files = dir.listFiles((d, name) -> FILENAME_PATTERN.matcher(name).matches());
        if (files == null || files.length == 0) return "暂无";
        File latest = Arrays.stream(files).max(Comparator.comparingLong(File::lastModified)).orElse(null);
        if (latest == null) return "暂无";
        return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date(latest.lastModified()));
    }

    private String humanReadableSize(long bytes) {
        if (bytes < 1024) return bytes + " B";
        if (bytes < 1024 * 1024) return String.format("%.1f KB", bytes / 1024.0);
        if (bytes < 1024L * 1024 * 1024) return String.format("%.1f MB", bytes / 1024.0 / 1024);
        return String.format("%.1f GB", bytes / 1024.0 / 1024 / 1024);
    }

    private static class DbConn {
        String host;
        String port;
        String dbName;
    }

    private static class ExecResult {
        boolean success;
        String errorMsg;
    }
}
