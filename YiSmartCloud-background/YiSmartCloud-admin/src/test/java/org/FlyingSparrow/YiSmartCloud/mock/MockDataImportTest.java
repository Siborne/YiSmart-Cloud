package org.FlyingSparrow.YiSmartCloud.mock;

import org.junit.jupiter.api.Test;
import org.springframework.core.io.FileSystemResource;
import org.springframework.jdbc.datasource.init.ScriptUtils;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 统一导入 sql/mock 下的演示数据，并校验各业务模块是否已有可用数据。
 *
 * <p>运行前可通过环境变量覆盖数据库连接：
 * MYSQL_PASSWORD（必填）、MYSQL_USER、MYSQL_HOST、MYSQL_PORT、MYSQL_DATABASE、MOCK_SQL_DIR。</p>
 */
class MockDataImportTest {

    private static final String DEFAULT_HOST = "127.0.0.1";
    private static final String DEFAULT_PORT = "3306";
    private static final String DEFAULT_DATABASE = "yismart_could";
    private static final String DEFAULT_USER = "yismart";

    @Test
    void importAllMockSqlAndVerifyModuleData() throws Exception {
        Path sqlDir = resolveSqlDir();
        List<Path> scripts;
        try (Stream<Path> stream = Files.list(sqlDir)) {
            scripts = stream
                    .filter(path -> path.getFileName().toString().endsWith(".sql"))
                    .sorted()
                    .collect(Collectors.toList());
        }
        assertTrue(scripts.size() >= 5, "sql/mock 下应至少包含 5 个按模块拆分的 SQL 文件");

        String password = env("MYSQL_PASSWORD", null);
        if (password == null || password.isBlank()) {
            throw new IllegalStateException(
                    "未设置 MYSQL_PASSWORD。请先执行：$env:MYSQL_PASSWORD=(docker exec yismart-mysql printenv MYSQL_PASSWORD).Trim()");
        }

        String url = String.format(
                "jdbc:mysql://%s:%s/%s?useUnicode=true&characterEncoding=utf8&useSSL=false"
                        + "&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai",
                env("MYSQL_HOST", DEFAULT_HOST),
                env("MYSQL_PORT", DEFAULT_PORT),
                env("MYSQL_DATABASE", DEFAULT_DATABASE));
        String user = env("MYSQL_USER", DEFAULT_USER);

        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection connection = DriverManager.getConnection(url, user, password)) {
            connection.setAutoCommit(true);
            System.out.println("[mock] database = " + url);
            System.out.println("[mock] sql dir  = " + sqlDir);

            for (Path script : scripts) {
                System.out.println("[mock] importing " + script.getFileName());
                ScriptUtils.executeSqlScript(
                        connection,
                        new org.springframework.core.io.support.EncodedResource(
                                new FileSystemResource(script), StandardCharsets.UTF_8));
            }

            verifyCounts(connection);
            verifyRelations(connection);
            System.out.println("[mock] all checks passed");
        } catch (Exception ex) {
            throw new IllegalStateException(
                    "Mock SQL 导入失败。请确认 MySQL 容器运行、MYSQL_PASSWORD 正确，且数据库已完成初始化。", ex);
        }
    }

    private static void verifyCounts(Connection connection) throws SQLException {
        assertMinimum(connection, "楼层", "floor", "id BETWEEN 900001 AND 900099", 4);
        assertMinimum(connection, "房间", "room", "id BETWEEN 900101 AND 900199", 12);
        assertMinimum(connection, "床位", "bed", "id BETWEEN 900201 AND 900299", 32);
        assertMinimum(connection, "老人档案", "elder_info", "id BETWEEN 900301 AND 900399", 24);
        assertMinimum(connection, "家属", "family_member", "id BETWEEN 900401 AND 900449", 12);
        assertMinimum(connection, "家属绑定", "family_elder_binding", "id BETWEEN 900451 AND 900499", 20);
        assertMinimum(connection, "护理计划", "nursing_plan", "id BETWEEN 900501 AND 900599", 6);
        assertMinimum(connection, "护理等级", "nursing_level", "id BETWEEN 900601 AND 900699", 6);
        assertMinimum(connection, "护理项目", "nursing_project", "id BETWEEN 900701 AND 900799", 14);
        assertMinimum(connection, "计划项目关联", "nursing_project_plan", "id BETWEEN 900801 AND 900899", 30);
        assertMinimum(connection, "入住登记", "check_in", "id BETWEEN 900901 AND 900949", 18);
        assertMinimum(connection, "入住配置", "check_in_config", "id BETWEEN 900951 AND 900999", 18);
        assertMinimum(connection, "入住记录", "check_in_record", "id BETWEEN 901001 AND 901049", 18);
        assertMinimum(connection, "合同", "contract", "id BETWEEN 901051 AND 901099", 18);
        assertMinimum(connection, "账单", "bill_detail", "id BETWEEN 901100 AND 901999", 48);
        assertMinimum(connection, "健康监测", "health_data_record", "id BETWEEN 910000 AND 910999", 90);
        assertMinimum(connection, "健康评估", "health_assessment", "id BETWEEN 920001 AND 920099", 12);
        assertMinimum(connection, "访客记录", "visit_record", "id BETWEEN 930001 AND 930099", 20);
        assertMinimum(connection, "预约", "reservation", "id BETWEEN 940001 AND 940099", 20);
        assertMinimum(connection, "家属服务订单", "member_service_order", "id BETWEEN 950001 AND 950099", 15);
        assertMinimum(connection, "系统用户", "sys_user", "user_id BETWEEN 900001 AND 900099", 8);
        assertMinimum(connection, "系统公告", "sys_notice", "notice_id BETWEEN 900001 AND 900099", 5);
        assertMinimum(connection, "定时任务日志", "sys_job_log", "job_log_id BETWEEN 900001 AND 900099", 10);
        assertMinimum(connection, "登录日志", "sys_logininfor", "info_id BETWEEN 900001 AND 900099", 30);
        assertMinimum(connection, "操作日志", "sys_oper_log", "oper_id BETWEEN 900001 AND 900099", 30);
    }

    private static void verifyRelations(Connection connection) throws SQLException {
        assertEquals(0, count(connection,
                "SELECT COUNT(*) FROM check_in c LEFT JOIN elder_info e ON e.id = c.elder_id "
                        + "WHERE c.id BETWEEN 900901 AND 900949 AND e.id IS NULL"),
                "入住登记存在未匹配的老人档案");
        assertEquals(0, count(connection,
                "SELECT COUNT(*) FROM check_in_config c LEFT JOIN check_in i ON i.id = c.check_in_id "
                        + "WHERE c.id BETWEEN 900951 AND 900999 AND i.id IS NULL"),
                "入住配置存在未匹配的入住登记");
        assertEquals(0, count(connection,
                "SELECT COUNT(*) FROM check_in_record r "
                        + "LEFT JOIN elder_info e ON e.id = r.elder_id "
                        + "LEFT JOIN bed b ON b.id = r.bed_id "
                        + "LEFT JOIN nursing_level l ON l.id = r.nursing_level_id "
                        + "WHERE r.id BETWEEN 901001 AND 901049 "
                        + "AND (e.id IS NULL OR b.id IS NULL OR l.id IS NULL)"),
                "入住记录存在未匹配的老人、床位或护理等级");
        assertEquals(0, count(connection,
                "SELECT COUNT(*) FROM bill_detail b LEFT JOIN elder_info e ON e.id = b.elder_id "
                        + "WHERE b.id BETWEEN 901100 AND 901999 AND e.id IS NULL"),
                "账单存在未匹配的老人档案");
        assertEquals(0, count(connection,
                "SELECT COUNT(*) FROM member_service_order o "
                        + "LEFT JOIN family_member m ON m.id = o.family_member_id "
                        + "LEFT JOIN elder_info e ON e.id = o.elder_id "
                        + "LEFT JOIN nursing_project p ON p.id = o.project_id "
                        + "WHERE o.id BETWEEN 950001 AND 950099 "
                        + "AND (m.id IS NULL OR e.id IS NULL OR p.id IS NULL)"),
                "家属服务订单存在未匹配的家属、老人或护理项目");
        assertEquals(20, count(connection,
                "SELECT COUNT(*) FROM family_elder_binding "
                        + "WHERE id BETWEEN 900451 AND 900499 AND is_deleted = 0"),
                "家属绑定数量异常");
    }

    private static void assertMinimum(Connection connection, String label, String table,
                                      String condition, int minimum) throws SQLException {
        int actual = count(connection, "SELECT COUNT(*) FROM " + table + " WHERE " + condition);
        System.out.printf("[mock] %-14s %4d rows%n", label + ":", actual);
        assertTrue(actual >= minimum,
                String.format("%s 数据不足：期望至少 %d 条，实际 %d 条（%s）", label, minimum, actual, table));
    }

    private static int count(Connection connection, String sql) throws SQLException {
        try (Statement statement = connection.createStatement();
             ResultSet resultSet = statement.executeQuery(sql)) {
            assertTrue(resultSet.next(), "计数查询没有返回结果：" + sql);
            return resultSet.getInt(1);
        }
    }

    private static Path resolveSqlDir() throws IOException {
        String configured = env("MOCK_SQL_DIR", null);
        if (configured != null && !configured.isBlank()) {
            Path path = Paths.get(configured).toAbsolutePath().normalize();
            if (Files.isDirectory(path)) {
                return path;
            }
            throw new IOException("MOCK_SQL_DIR 不存在：" + path);
        }

        Path current = Paths.get(System.getProperty("user.dir")).toAbsolutePath().normalize();
        for (int depth = 0; depth < 8 && current != null; depth++) {
            Path direct = current.resolve("sql").resolve("mock");
            if (Files.isDirectory(direct)) {
                return direct;
            }
            Path backend = current.resolve("YiSmartCloud-background").resolve("sql").resolve("mock");
            if (Files.isDirectory(backend)) {
                return backend;
            }
            current = current.getParent();
        }
        throw new IOException("未找到 sql/mock 目录，请设置 MOCK_SQL_DIR 指向 mock SQL 所在目录");
    }

    private static String env(String name, String defaultValue) {
        String value = System.getenv(name);
        return value == null || value.isBlank() ? defaultValue : value.trim();
    }
}
