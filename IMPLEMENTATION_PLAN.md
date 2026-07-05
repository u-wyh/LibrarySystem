# LibrarySystem 扩展功能实现计划（Agents 可执行版）

> **目标：** 在现有图书管理系统（Spring MVC + MyBatis + openGauss）基础上，增量实现四大核心模块。  
> **原则：** 每个步骤均可独立验证（验收标准明确），步骤间有严格前后置依赖，Agents 可按序号顺序执行。  
> **技术栈基线：** Java 8, Spring 4.2.2, MyBatis 3.4, openGauss, Maven WAR, JSP + Bootstrap

---

## 📦 模块 0：前置准备与环境确认（1 步）

### 0.1 确认开发环境可用
- [ ] Maven 编译通过：`mvn clean compile`
- [ ] 数据库连接可用：检查 `src/main/resources/db.properties` 中的 openGauss 连接串
- [ ] 项目能正常部署（Tomcat 7 插件：`mvn tomcat7:run`）
- [ ] 已有表结构：`admin`, `class_info`, `book_info`, `reader_info`, `reader_card`, `lend_list`, `register_qualification`

**验收标准：** `mvn clean compile` 无报错，`mvn tomcat7:run` 可访问首页。

---

## 📦 模块 1：数据库扩展 + 触发器与存储过程（5 步）

### 1.1 新增表——创建扩展业务表 ✅ 已完成
**文件：** `src/main/resources/sql/extension_tables.sql`

建表 SQL（追加到迁移脚本）：

| 表名 | 用途 | 核心字段 |
|---|---|---|
| `book_reservation` | 预约排队 | `resv_id, book_id, reader_id, resv_date, status(排队/已锁定/已取消/已完成/已过期)` |
| `reader_credit` | 信用分 | `reader_id, credit_score(0-120), total_borrowed, total_returned, total_fined, credit_level` |
| `fine_record` | 罚单 | `fine_id, reader_id, lend_ser_num, fine_amount, fine_reason, fine_date, paid_status` |
| `book_reviews` | 短评 | `review_id, book_id, reader_id, rating(1-5), content, review_date` |
| `message_box` | 通知消息 | `msg_id, reader_id, title, content, msg_type, is_read, create_date` |
| `book_purchase_suggestion` | 图书荐购 | `sugg_id, reader_id, book_name, isbn, author, reason, status, create_date` |
| `reader_annual_report` | 年度阅读报告 | `report_id, reader_id, year, total_borrowed, category_stats_json, monthly_stats_json, radar_data_json, recommend_books_json` |

**验收标准：** SQL 脚本执行后 7 张新表创建成功，外键约束正确。

**已实现文件：** `src/main/resources/sql/extension_tables.sql` — 7 张表含 COMMENT、CHECK 约束、外键级联

### 1.2 新增 book_info 字段——增加借阅状态与馆藏信息 ✅ 已完成
- `book_info` 表新增字段：
  - `status VARCHAR(16) DEFAULT '在馆'` — 在馆/借出/全部借出/破损/遗失
  - `location VARCHAR(64)` — 馆藏位置（如 A区-3楼-文学区）
  - `shelf_no VARCHAR(32)` — 书架编号
  - `total_stock INT DEFAULT 0` — 总库存（number 改为可借数量）
- 关联更新 Book.java + book.xml 映射 + 5 个 JSP 详情/编辑/列表页

**验收标准：** 新字段可正常 insert/select/update，编译通过。

**已实现文件：**
- `src/main/resources/sql/extension_book_info.sql` — ALTER TABLE + 数据迁移（自动分配馆藏区域）
- `src/main/java/com/library/bean/Book.java` — 新增 4 字段 + getter/setter
- `src/main/resources/MyBatis/book.xml` — INSERT/UPDATE 包含新字段
- `admin_book_detail.jsp` / `reader_book_detail.jsp` / `admin_book_edit.jsp` / `admin_book_add.jsp` / `admin_books.jsp` — 新增字段展示与编辑

### 1.3 创建触发器——lend_list 变动时自动同步 book_info 状态 ✅ 已完成
**文件：** `src/main/resources/sql/triggers.sql`

- **`trg_lend_insert`**：插入借阅记录时，`book_info.number` -1，若 `number <= 0` 则 `status = '全部借出'`
- **`trg_lend_update_back`**：更新归还日期时，`book_info.number` +1，自动设 `status = '在馆'`
- **`trg_reservation_status`**：预约的图书归还时，第一条排队记录自动变 `已锁定`，并写入 `message_box`
- 同步移除 Java 侧冗余的 `lendBookTwo` / `returnBookTwo` 方法（lend.xml + LendDao + LendService）

**验收标准：** 借书后 `book_info.number` 减 1，还书后加 1，状态联动正确。

**已实现文件：**
- `src/main/resources/sql/triggers.sql` — 3 个触发器函数 + 3 个触发器绑定
- `src/main/resources/MyBatis/lend.xml` — 移除冗余库存操作 SQL
- `src/main/java/com/library/dao/LendDao.java` — 移除冗余方法
- `src/main/java/com/library/service/LendService.java` — 简化为单向调用

### 1.4 创建存储过程——逾期审查与罚款计算 ✅ 已完成
**文件：** `src/main/resources/sql/stored_procedures.sql`

**`sp_calculate_overdue_fines(start_date, end_date)`**
- 扫描 `lend_list` 中 `back_date IS NULL` 且 `lend_date + 30天 < NOW()` 的借阅记录
- 计算滞纳金：`(NOW - lend_date - 30天) * 0.5元/天`
- 写入 `fine_record`（若已存在则跳过）
- 扣除信用分：`reader_credit.credit_score = credit_score - max(5, fine_amount/10)`
- 当 `credit_score < 60` 时，自动设 `credit_level = '冻结'`
- 自动初始化现有读者信用分记录（首次调用时自动插入）

**验收标准：** 对有 40 天未还图书的读者运行存储过程，生成对应滞纳金罚单并扣分。

**已实现文件：**
- `src/main/resources/sql/stored_procedures.sql` — 3 个存储过程函数
- `src/main/java/com/library/dao/ProcedureDao.java` — DAO 调用层
- `src/main/java/com/library/service/ProcedureService.java` — 业务封装
- `src/main/java/com/library/controller/ProcedureController.java` — 管理员触发接口
- `src/main/resources/MyBatis/procedure.xml` — MyBatis 映射

### 1.5 存储过程结果联动——消息通知自动生成 ✅ 已完成
- `sp_calculate_overdue_fines` 末尾自动生成"催还通知"写入 `message_box`（`msg_type='OVERDUE_REMIND'`）
- 新增存储过程 `sp_process_expired_reservations()`：清理已锁定超过 48h 的预约 → 自动取消 → 通知原预约者 → 顺延下一位
- 新增存储过程 `sp_confirm_pickup(resv_id)`：馆员确认取书 → 预约变"已完成" → 创建借阅记录 → 发送取书成功通知

**验收标准：** 逾期读者能查到催还通知；预约图书入馆后预约者收到到馆通知。

---

## 📦 模块 2：细粒度多角色权限 + 信用分制（6 步）

### 2.1 数据库——角色与权限表
```sql
CREATE TABLE sys_role (
    role_id INTEGER PRIMARY KEY,
    role_name VARCHAR(32) NOT NULL,       -- SYSTEM_ADMIN / LIBRARIAN / TEACHER / STUDENT
    role_desc VARCHAR(128)
);

CREATE TABLE sys_permission (
    perm_id INTEGER PRIMARY KEY,
    perm_code VARCHAR(64) NOT NULL UNIQUE, -- e.g. book:create, book:delete, lend:approve
    perm_name VARCHAR(64)
);

CREATE TABLE sys_role_permission (
    role_id INTEGER REFERENCES sys_role(role_id),
    perm_id INTEGER REFERENCES sys_permission(perm_id),
    PRIMARY KEY (role_id, perm_id)
);
```

**权限矩阵设计：**

| 权限码 | 系统管理员 | 馆员 | 教师 | 学生 |
|---|---|---|---|---|
| `book:view` | ✓ | ✓ | ✓ | ✓ |
| `book:create` | ✓ | ✓ | — | — |
| `book:edit` | ✓ | ✓ | — | — |
| `book:delete` | ✓ | — | — | — |
| `reader:manage` | ✓ | ✓限查询 | — | — |
| `lend:create` | ✓ | ✓ | — | — |
| `lend:return` | ✓ | ✓ | — | — |
| `lend:approve_reserve` | ✓ | ✓ | — | — |
| `fine:process` | ✓ | ✓ | — | — |
| `report:view_all` | ✓ | — | — | — |
| `report:view_self` | ✓ | ✓ | ✓ | ✓ |
| `purchase:approve` | ✓ | ✓ | — | — |
| `purchase:suggest` | ✓ | — | ✓ | ✓ |

**验收标准：** 4 个角色、权限数据初始化完毕，关联关系正确。

### 2.2 现有多角色重构——Admin 表扩展与 Librarian 表新增
- **`admin` 表**保持不变，但增加 `role_id INT DEFAULT 1` 引用 `sys_role`
- **新增 `librarian` 表**：`lib_id, name, employee_no, password, role_id, phone, email, status`
- **`reader_info` 表**增加 `role_id INT DEFAULT 4`（学生=4, 教师=3）
- 现有 `admin` 数据 migrate：`admin_id=123456 → role_id=1 (SYSTEM_ADMIN)`

**验收标准：** 管理员/读者表均关联角色，登录后 session 中能获取 role_id。

### 2.3 权限拦截器——基于 Spring Interceptor 的权限校验
**新建：** `src/main/java/com/library/interceptor/PermissionInterceptor.java`

- 从 session 获取当前用户角色
- 匹配当前请求 URL 对应的权限码（通过 URL-permission 映射配置）
- 无权限 → 跳转 403 页面 (`/WEB-INF/jsp/403.jsp`)
- 在 `book-servlet.xml` 中注册拦截器

**URL-权限映射规则示例：**
```
/admin_books.html          → book:view, book:create, book:edit
/book_add_do.html          → book:create
/delete_book.html          → book:delete
/allreaders.html           → reader:manage
/lendlist.html             → lend:create, lend:return
```

**验收标准：** 学生角色访问 `/admin_books.html` 正常（可查看图书），访问 `/book_add_do.html` 跳转 403。

### 2.4 信用分机制实现
**新建：** `CreditService.java`, `CreditController.java`, `credit.xml（MyBatis Mapper）`

**信用分规则：**
- 初始：`100` 分
- 按时还书（≤30天）：+2 分/次（上限 120）
- 逾期 ≤7天：-5 分/次
- 逾期 8-30天：-10 分/次
- 逾期 >30天：-20 分/次
- 遗失图书：-50 分/次 + 赔款
- `credit_score < 60` → 冻结借阅权限（拦截器检查）
- `credit_score ≥ 90` → 享受特权（借阅上限从 5 本提升到 10 本，借期 60 天）
- 补还后可恢复：一次性还清所有逾期 → 恢复至 60 分

**新建 JSP 页面：** `reader_credit.jsp` — 显示当前信用分、等级、历史扣分明细

**验收标准：** 读者页面可查看信用分和扣分明细；信用分低于 60 时无法借书。

### 2.5 馆员操作闭环——预约审核、罚金处理、破损/遗失登记
**新建：** `LibrarianController.java`, `LibrarianService.java`

**功能列表：**
| 功能 | URL | 说明 |
|---|---|---|
| 预约审核列表 | `/lib/reservations.html` | 显示待审核/已锁定预约 |
| 确认到馆取书 | `/lib/pickup_confirm.html` | 读者到馆取书，关闭预约 |
| 取消预约 | `/lib/reservation_cancel.html` | 馆员手动取消 |
| 罚金处理 | `/lib/fine_process.html` | 确认缴费、减免、登记 |
| 破损登记 | `/lib/damage_report.html` | 图书状态变"破损"，扣除馆员信用 |
| 遗失登记 | `/lib/lost_report.html` | 图书状态变"遗失"，触发赔偿流程 |
| 图书盘点 | `/lib/inventory.html` | 图书状态批量校验 |

**新增 JSP：** `lib_reservations.jsp`, `lib_fines.jsp`, `lib_damage.jsp`, `lib_inventory.jsp`  
**新增 Header：** `librarian_header.jsp` — 馆员专属导航菜单

**验收标准：** 馆员可查看预约列表、确认取书、处理罚金；破损/遗失后图书状态变更正确。

### 2.6 系统管理员专属管理界面
**升级 `admin_main.jsp`：**
- 增加管理菜单：角色管理、权限分配、馆员账号管理、系统日志、数据备份
- **新增页面：**
  - `admin_role_mgmt.jsp` — 角色 CRUD
  - `admin_librarian_mgmt.jsp` — 馆员账号管理
  - `admin_system_log.jsp` — 操作日志查看
  - `admin_data_backup.jsp` — 数据库备份触发

**验收标准：** 系统管理员可管理角色与馆员账号，普通馆员看不到这些菜单。

---

## 📦 模块 3：读者自助服务（7 步）

### 3.1 在线预约排队
**新建：** `ReservationController.java`, `ReservationService.java`, `reservation.xml`

**流程：**
1. 读者在图书详情页点击"预约" → `POST /reservation/add.html`
2. 校验：该书是否全部借出、读者是否已借该书、信用分是否达标
3. 插入 `book_reservation`，`status='排队中'`，写入排队序号
4. 图书归还时触发器自动将第一条排队记录改为"已锁定"
5. 读者收到消息通知
6. 读者在预约页面确认取书（锁定后 48h 内有效）

**页面：**
- `reader_reservation.jsp` — 我的预约列表（排队中/已锁定/已完成/已取消）
- 图书详情页 `reader_book_detail.jsp` 增加"预约"按钮

**验收标准：** 图书全部借出后读者可预约，预约后在"我的预约"页面能查到，归还后状态变为"已锁定"。

### 3.2 图书荐购
**新建：** `PurchaseController.java`, `PurchaseService.java`, `purchase.xml`

**读者端：**
- `reader_suggest.jsp` — 提交荐购表单（书名、ISBN、作者、推荐理由）
- `POST /suggest/add.html` — 提交后插入 `book_purchase_suggestion`

**馆员端：**
- `lib_suggestions.jsp` — 查看所有荐购，支持审核通过/驳回
- 审核通过后自动创建 `book_info` 中的图书记录草稿（可编辑）

**验收标准：** 读者可提交荐购；馆员端可查看和审核。

### 3.3 多维查询中心——借阅历史
**升级：** `mylend.html` → 增加筛选与高级查询

**功能：**
- 时间范围筛选（开始日期 ~ 结束日期）
- 状态筛选：全部 / 借出未还 / 已归还 / 逾期
- 图书名称关键字搜索
- 分页显示

**新建：** `myLendHistory.jsp` — 借阅历史明细页

**验收标准：** 读者可按日期、状态、关键字筛选借阅记录。

### 3.4 超期明细查询
**新建页面：** `reader_overdue_detail.jsp`

- 显示当前所有逾期图书及天数、滞纳金金额
- 显示历史逾期记录及缴纳状态
- 关联 `fine_record` 表展示每次罚款明细

**验收标准：** 逾期读者可查看所有逾期明细、天数和欠费金额。

### 3.5 信用扣分记录
**新建页面：** `reader_credit_history.jsp`

- 显示信用分变动时间线（每次变动的时间、变动原因、变动分值、当前分）
- 支持按时间排序

**验收标准：** 信用分每次变更均有记录可查。

### 3.6 年度阅读报告
**新建：** `AnnualReportService.java`

**功能：**
- 统计读者本年借阅数量、分类分布、月度借阅趋势
- 生成雷达图画像（五大维度：文学素养、科技探索、社科视野、艺术鉴赏、综合学习）
- 个性化推荐（基于借阅最多的分类推荐同类图书）

**前端：**
- 使用 ECharts/Chart.js 绘制雷达图
- `reader_annual_report.jsp` — 报告展示页
- 报告可查看往年历史

**验收标准：** 读者可查看本年度阅读报告，雷达图显示正常，推荐图书合理。

### 3.7 电子阅览证
**新建页面：** `reader_ecard.jsp`

- 显示读者基本信息（照片、姓名、学号、类型）
- 使用 qrcode.js 生成包含读者编号的二维码（可用于扫码借书）
- 样式仿实体阅览证

**验收标准：** 页面展示电子阅览证，二维码可扫码识别出读者编号。

---

## 📦 模块 4：大数据统计分析与辅助交互（6 步）

### 4.1 馆长端——全馆资产大盘
**新建：** `DirectorController.java`, `DirectorService.java`, `director.jsp` 系列

**页面：** `director_dashboard.jsp`

**数据统计：**
- 全馆资产总览卡片：总藏书量、总读者数、当月借阅量、当月逾期率、当月新增图书
- **年度采购比例（饼图）：** 按分类统计本年度新增图书比例
- **月度借阅趋势（折线图）：** 近 12 个月借阅量变化
- **热门分类排行（柱状图）：** 各分类借阅量 Top 10
- **读者活跃度：** 按读者类型统计借阅占比

**技术：** ECharts CDN 引入，后端返回 JSON 数据，前端渲染图表

**验收标准：** 全馆资产数据展示完整，三个图表均正常渲染。

### 4.2 馆员端——本周逾期列表与催还
**页面：** `lib_overdue_dashboard.jsp`

**功能：**
- 本周逾期图书列表（读者名、书名、逾期天数、滞纳金）
- 催还 Top 10（按逾期天数降序排列）
- 一键催还按钮：生成 `message_box` 通知并记录操作日志
- Excel 导出催还名单

**验收标准：** 馆员可查看本周逾期列表，一键生成催还通知，导出 Excel。

### 4.3 读者端——阅读画像雷达图与推荐
**整合** 3.6 的年度报告功能，在读者首页增加雷达图入口 **卡片入口**：
- 读者首页简易卡片：阅读画像速览（从年度报告取最新数据）
- 相关图书推荐组件：基于读者借阅分类偏好

**验收标准：** 读者首页显示阅读画像速览和推荐图书列表。

### 4.4 消息盒子
**新建：** `MessageController.java`, `MessageService.java`, `message.xml`

**页面：** `reader_messages.jsp`

**功能：**
- 消息列表（按时间倒序，分页）
- 消息类型筛选：全部 / 催还通知 / 到馆通知 / 系统通知
- 未读消息标记(红点/粗体)，已读/未读切换
- 批量标记已读、单条删除

**Header 集成：** 读者导航栏增加"消息"入口及未读数量角标

**验收标准：** 读者能查看所有消息，有未读角标提示，可筛选和批量操作。

### 4.5 Excel 导出（通用工具）
**新建：** `ExcelExportUtil.java` — 通用 Excel 导出工具类

**支持导出：**
- 借阅记录列表
- 逾期清单
- 催还 Top 10
- 图书清单
- 读者清单

**实现：** 基于 Apache POI（已有依赖），返回 `application/vnd.ms-excel` 响应流

**验收标准：** 列表页面有"导出 Excel"按钮，点击后下载正确的 xlsx 文件。

### 4.6 二维码生成（通用工具）
**新建：** `QRCodeUtil.java` — 基于 zxing 的二维码工具类

**依赖添加：**
```xml
<dependency>
    <groupId>com.google.zxing</groupId>
    <artifactId>core</artifactId>
    <version>3.5.2</version>
</dependency>
<dependency>
    <groupId>com.google.zxing</groupId>
    <artifactId>javase</artifactId>
    <version>3.5.2</version>
</dependency>
```

**功能：**
- 电子阅览证二维码（读者编号编码）
- 图书二维码（图书编号编码，可扫码查书）
- 生成后以 Base64 图片流返回前端

**验收标准：** 电子阅览证二维码展示正常，扫码可还原为读者编号。

---

## 📦 模块 5：集成与完善（3 步）

### 5.1 导航菜单更新
- `admin_header.jsp` → 增加模块 2.5/2.6 的馆员/管理员新入口
- `reader_header.jsp` → 增加消息盒子角标、预约入口、年度报告入口、电子阅览证入口
- 新增 `librarian_header.jsp` → 馆员专属导航

### 5.2 拦截器链完善
- `LoginInterceptor` — 检查所有请求是否已登录
- `PermissionInterceptor` — 检查角色权限
- `CreditInterceptor` — 检查信用分是否冻结（借阅相关请求）
- 公开 URL 白名单：`/login*`, `/static/*`, `/css/*`, `/js/*`, `/img/*`

### 5.3 全量 SQL 迁移脚本整合
**文件：** `src/main/resources/sql/migration_v2.sql`

将模块 1-2 的所有 DDL/DML 整合为一份迁移脚本：
1. 新表创建
2. book_info 扩展字段
3. 触发器创建
4. 存储过程创建
5. 角色/权限数据初始化
6. 现有多角色数据迁移

**验收标准：** 在空数据库执行一次迁移脚本，项目可正常运行登录。

---

## 📅 建议执行顺序与依赖关系

```
模块 0（环境确认）
  └─→ 模块 1（数据库扩展）—— 基础依赖
        └─→ 1.1 新表 → 1.2 扩展字段 → 1.3 触发器 → 1.4 存储过程 → 1.5 消息联动
        └─→ 模块 2（权限+信用）—— 依赖 1.1 的 reader_credit 表
              ├─ 2.1 角色表 → 2.2 多角色重构 → 2.3 拦截器
              ├─ 2.4 信用分（依赖 1.1 fine_record）
              ├─ 2.5 馆员操作（依赖 1.1 book_reservation, fine_record）
              └─ 2.6 管理员界面
        └─→ 模块 3（读者自助）—— 依赖 2.3 拦截器 + 1.1 新表
              ├─ 3.1 预约排队（依赖 1.1 book_reservation + 1.3 触发器）
              ├─ 3.2 图书荐购
              ├─ 3.3/3.4/3.5 查询中心
              ├─ 3.6 年度报告
              └─ 3.7 电子阅览证（依赖 4.6 二维码）
        └─→ 模块 4（统计分析）—— 依赖已有数据 + 2.3 拦截器
              ├─ 4.1 馆长端大盘（依赖 4.5 Excel + ECharts）
              ├─ 4.2 馆员端逾期（依赖 4.5 Excel）
              ├─ 4.3 读者画像（依赖 3.6 报告）
              ├─ 4.4 消息盒子（依赖 1.5 通知 + 1.1 message_box）
              ├─ 4.5 Excel 导出
              └─ 4.6 二维码
        └─→ 模块 5（集成完善）—— 所有模块完成后执行
```

---

## ✅ 验收总清单（Checklist）

### 模块 1
- [x] 1.1 新表创建并设置外键
- [x] 1.2 book_info 扩展字段生效
- [x] 1.3 触发器：借书还书联动库存和状态
- [x] 1.4 存储过程生成逾期罚单并扣分
- [x] 1.5 催还/到馆消息自动通知

### 模块 2
- [ ] 2.1 角色权限表初始化
- [ ] 2.2 多角色数据迁移完成
- [ ] 2.3 权限拦截器，角色 URL 鉴权
- [ ] 2.4 信用分计算与冻结/特权逻辑
- [ ] 2.5 馆员操作闭环
- [ ] 2.6 系统管理员专属界面

### 模块 3
- [ ] 3.1 在线预约排队 + 48h 锁定机制
- [ ] 3.2 图书荐购提交+审核
- [ ] 3.3 借阅历史多维查询
- [ ] 3.4 超期明细展示
- [ ] 3.5 信用扣分时间线
- [ ] 3.6 年度阅读报告+雷达图
- [ ] 3.7 电子阅览证+二维码

### 模块 4
- [ ] 4.1 馆长端大盘：3 种图表
- [ ] 4.2 馆员端催还列表 + Excel 导出
- [ ] 4.3 读者首页画像卡片+推荐
- [ ] 4.4 消息盒子（类型筛选/未读角标）
- [ ] 4.5 Excel 导出工具
- [ ] 4.6 二维码生成工具

### 模块 5
- [ ] 5.1 导航菜单统一更新
- [ ] 5.2 拦截器链完整
- [ ] 5.3 全量迁移脚本可执行

---

## 📁 新增文件总览（按模块分类）

### Module 1
```
src/main/resources/sql/extension_tables.sql        ✅ done
src/main/resources/sql/extension_book_info.sql     ✅ done
src/main/resources/sql/triggers.sql                ✅ done
src/main/resources/sql/stored_procedures.sql       ✅ done
```

### Module 2
```
src/main/java/com/library/bean/SysRole.java
src/main/java/com/library/bean/SysPermission.java
src/main/java/com/library/bean/Librarian.java
src/main/java/com/library/dao/RoleDao.java
src/main/java/com/library/dao/PermissionDao.java
src/main/java/com/library/dao/LibrarianDao.java
src/main/java/com/library/dao/CreditDao.java
src/main/java/com/library/service/RoleService.java
src/main/java/com/library/service/PermissionService.java
src/main/java/com/library/service/CreditService.java
src/main/java/com/library/service/LibrarianService.java
src/main/java/com/library/controller/LibrarianController.java
src/main/java/com/library/controller/CreditController.java
src/main/java/com/library/interceptor/PermissionInterceptor.java
src/main/java/com/library/interceptor/CreditInterceptor.java
src/main/resources/MyBatis/role.xml
src/main/resources/MyBatis/credit.xml
src/main/resources/MyBatis/librarian.xml
src/main/webapp/WEB-INF/jsp/librarian_header.jsp
src/main/webapp/WEB-INF/jsp/reader_credit.jsp
src/main/webapp/WEB-INF/jsp/reader_credit_history.jsp
src/main/webapp/WEB-INF/jsp/lib_reservations.jsp
src/main/webapp/WEB-INF/jsp/lib_fines.jsp
src/main/webapp/WEB-INF/jsp/lib_damage.jsp
src/main/webapp/WEB-INF/jsp/lib_inventory.jsp
src/main/webapp/WEB-INF/jsp/lib_overdue_dashboard.jsp
src/main/webapp/WEB-INF/jsp/403.jsp
src/main/webapp/WEB-INF/jsp/admin_role_mgmt.jsp
src/main/webapp/WEB-INF/jsp/admin_librarian_mgmt.jsp
src/main/webapp/WEB-INF/jsp/admin_system_log.jsp
src/main/webapp/WEB-INF/jsp/admin_data_backup.jsp
```

### Module 3
```
src/main/java/com/library/bean/BookReservation.java
src/main/java/com/library/bean/BookReview.java
src/main/java/com/library/bean/PurchaseSuggestion.java
src/main/java/com/library/bean/AnnualReport.java
src/main/java/com/library/dao/ReservationDao.java
src/main/java/com/library/dao/PurchaseDao.java
src/main/java/com/library/dao/ReviewDao.java
src/main/java/com/library/dao/AnnualReportDao.java
src/main/java/com/library/service/ReservationService.java
src/main/java/com/library/service/PurchaseService.java
src/main/java/com/library/service/ReviewService.java
src/main/java/com/library/service/AnnualReportService.java
src/main/java/com/library/controller/ReservationController.java
src/main/java/com/library/controller/PurchaseController.java
src/main/java/com/library/controller/ReviewController.java
src/main/java/com/library/controller/AnnualReportController.java
src/main/resources/MyBatis/reservation.xml
src/main/resources/MyBatis/purchase.xml
src/main/resources/MyBatis/review.xml
src/main/resources/MyBatis/annual_report.xml
src/main/webapp/WEB-INF/jsp/reader_reservation.jsp
src/main/webapp/WEB-INF/jsp/reader_suggest.jsp
src/main/webapp/WEB-INF/jsp/lib_suggestions.jsp
src/main/webapp/WEB-INF/jsp/reader_overdue_detail.jsp
src/main/webapp/WEB-INF/jsp/reader_annual_report.jsp
src/main/webapp/WEB-INF/jsp/reader_ecard.jsp
```

### Module 4
```
src/main/java/com/library/bean/Message.java
src/main/java/com/library/dao/MessageDao.java
src/main/java/com/library/service/MessageService.java
src/main/java/com/library/service/DirectorService.java
src/main/java/com/library/controller/MessageController.java
src/main/java/com/library/controller/DirectorController.java
src/main/java/com/library/util/ExcelExportUtil.java
src/main/java/com/library/util/QRCodeUtil.java
src/main/resources/MyBatis/message.xml
src/main/webapp/WEB-INF/jsp/director_dashboard.jsp
src/main/webapp/WEB-INF/jsp/reader_messages.jsp
```

---

## 🚀 Agent 开发建议

### 推荐执行方式
每个步骤交给一个独立 Agent 执行，按照以下模板编写 Prompt：

```
你在 LibrarySystem 项目中实现 [步骤编号.步骤名]。
项目路径：/root/workspace/LibrarySystem
技术栈：Spring MVC 4.2 + MyBatis 3.4 + openGauss + JSP + Bootstrap
现有代码在 src/main/java/com/library/ 下，按 bean/dao/service/controller 分包。
MyBatis XML 在 src/main/resources/MyBatis/。
JSP 在 src/main/webapp/WEB-INF/jsp/。
bean-servlet.xml 在 src/main/webapp/WEB-INF/。

[具体实现要求]
[验收标准]
```

### 并行建议
- **可并行**：3.3/3.4/3.5（查询页面）、4.5/4.6（工具类）
- **需串行**：模块 1 的所有步骤、模块 2 的所有步骤、模块 5
- **前置依赖**：严格遵守上面的依赖关系图

### 每个 Agent 的输出标准
1. 代码变更清单（改/增/删哪些文件）
2. 验收步骤（手动测试流程）
3. 回滚方案（如何撤销本次变更）
