# 成员 E 微信小程序任务完成与交接文档

## 1. 文档说明

本文档用于说明成员 E 负责的微信小程序开发成果、统一 JSON API、运行配置、验收方法和后续维护注意事项，供组内验收、代码合并和后续接手使用。

本次工作遵循以下原则：

- 只实现成员 E 分工中的微信小程序和接口适配任务。
- 复用网页版已有的 Service、DAO、MyBatis 和 openGauss 数据库，不重新实现其他成员的业务规则。
- 不修改其他成员负责的 JSP 页面、数据库表、业务 Service 和 AI 核心实现。
- 小程序接口统一使用 `/api/v1` 前缀，返回统一 JSON 数据。
- 当前成果是本地开发测试版，尚未上传微信平台、提交审核或正式发布。

## 2. 任务完成情况

根据《后续任务分工》，成员 E 负责：

1. 为小程序提供统一 JSON 接口。
2. 在小程序端同步网页版读者功能。
3. 编写主要接口说明文档。

目前已经完成：

| 任务 | 完成情况 | 说明 |
|---|---|---|
| 小程序统一 JSON API | 已完成 | 新增 `/api/v1` 接口，共 35 个业务端点 |
| 小程序前端 | 已完成 | 新增 `weapp/`，共 19 个页面 |
| 登录状态保持 | 已完成 | 使用原有 `HttpSession` 和 `JSESSIONID` Cookie |
| 读者功能同步 | 已完成 | 覆盖登录、注册、馆藏、借还、预约、互动、公告、消息、信用、画像、年度报告等功能 |
| 错误响应统一 | 已完成 | 固定返回 `code`、`message`、`data` |
| 日期兼容处理 | 已完成 | 兼容秒/毫秒时间戳和日期字符串 |
| 真机联调 | 已完成 | 已在同一局域网下完成登录、注册和主要功能测试 |
| 正式发布 | 未进行 | 仍需正式 AppID、备案域名、HTTPS 公网后端和微信审核 |

## 3. 项目架构

系统继续采用“前端入口不同、业务和数据共用”的结构：

```text
微信小程序页面
    │
    ▼
weapp/utils/request.js
    │  HTTP + JSON + JSESSIONID
    ▼
/api/v1/*
ApiController
    │
    ▼
网页版已有 Service
    │
    ▼
DAO / MyBatis
    │
    ▼
openGauss 数据库
```

各层职责如下：

| 层次 | 主要文件 | 职责 |
|---|---|---|
| 小程序视图层 | `weapp/pages/*/*.wxml`、`*.wxss` | 展示页面和样式 |
| 小程序交互层 | `weapp/pages/*/*.js` | 接收输入、调用接口、更新页面 |
| 小程序公共层 | `weapp/utils/request.js`、`date.js` | 请求、会话、错误和日期处理 |
| JSON API 层 | `ApiController.java`、`ApiResponse.java` | 参数校验、身份识别、数据组合和统一响应 |
| 原有业务层 | 各成员完成的 `Service` | 执行借阅、预约、收藏、评论等业务规则 |
| 原有数据层 | DAO、MyBatis、openGauss | 持久化和查询数据 |

这样可以保证网页版和小程序共用账号、馆藏、库存和业务规则。例如，小程序借出一本书后，网页版查询到的馆藏数量也会同步变化。

## 4. 主要代码和修改范围

### 4.1 新增后端文件

- `src/main/java/com/library/controller/ApiController.java`
  - 小程序统一 API 入口。
  - 复用已有 Service。
  - 从服务端 Session 获取当前读者身份。
  - 组合首页、详情、信用、画像和年度报告数据。
  - 对参数错误、未登录和服务器错误返回 JSON。
- `src/main/java/com/library/controller/ApiResponse.java`
  - 统一生成 `code/message/data` 响应结构。

### 4.2 必要的共享文件修改

- `src/main/java/com/library/interceptor/PermissionInterceptor.java`
  - 放行 `/api/v1/auth/login` 和 `/api/v1/auth/register`。
  - 未登录访问 `/api/v1/*` 时返回 JSON 401，不再跳转到 HTML 登录页。
  - 无权限访问 `/api/v1/*` 时返回 JSON 403。
  - 原有网页版权限映射和页面跳转逻辑保持不变。

这是本次唯一修改的既有共享代码文件。

### 4.3 新增小程序目录

- `weapp/app.js`：保存后端基础地址和本地登录 Cookie。
- `weapp/app.json`：注册页面、顶部标题和底部导航。
- `weapp/app.wxss`：全局样式。
- `weapp/utils/request.js`：统一网络请求和会话处理。
- `weapp/utils/date.js`：统一日期格式化。
- `weapp/pages/`：各业务页面。

`weapp/project.private.config.json` 是微信开发者工具生成的个人本地配置，不属于业务代码，交接或提交时不应纳入版本控制。

## 5. 小程序页面和功能

小程序共注册 19 个页面。页面标题尽量与网页版读者端保持一致。

| 页面 | 标题 | 主要功能 |
|---|---|---|
| `login` | 读者登录 | 账号密码登录、进入注册 |
| `register` | 读者注册 | 填写读者资料并生成登录账号 |
| `home` | 读者主页 | 信用摘要、常用入口、推荐图书、最新公告 |
| `books` | 图书查询 | 按书名、作者或关键词检索馆藏 |
| `book-detail` | 图书详情 | 借阅、预约、收藏、评分和评论 |
| `lends` | 我的借还 | 查看借阅记录、归还图书 |
| `reservations` | 我的预约 | 查看排队情况、取消预约 |
| `favorites` | 我的收藏 | 查看和取消收藏 |
| `rank` | 热门榜单 | 查看热门、借阅、收藏和评分榜 |
| `purchase` | 图书荐购 | 提交荐购、查看进度、撤回待审核申请 |
| `credit` | 我的信用 | 信用分、借阅权益、超期和变动记录 |
| `annual-report` | 年度报告 | 年度借阅统计、分类、月份和推荐 |
| `announcements` | 公告 | 查看当前读者可见公告 |
| `announcement-detail` | 公告详情 | 查看完整公告内容 |
| `messages` | 消息盒子 | 分类查看、标记已读、全部已读和删除 |
| `profile` | 个人信息 | 查看和修改资料、查看阅读兴趣画像 |
| `password` | 密码修改 | 校验旧密码并设置新密码 |
| `ai-chat` | AI 阅读助手 | 对接已有 AI 服务，异常时提供基础馆藏查询降级 |
| `me` | 我的 | 汇总个人业务入口和退出登录 |

底部导航保留四个高频入口：

- 首页
- 图书查询
- AI 助手
- 我的

管理员和馆员后台没有移植到小程序，因为成员 E 的任务范围是同步网页版读者端功能。

## 6. 关键业务流程

### 6.1 登录和会话

1. 登录页向 `POST /api/v1/auth/login` 发送读者账号和密码。
2. API 调用原有 `LoginService` 校验账号。
3. 登录成功后，服务端把 `readercard` 保存到 `HttpSession`。
4. `request.js` 从响应头提取 `JSESSIONID`，保存到小程序本地存储。
5. 后续请求自动携带 Cookie。
6. 会话失效时，接口返回 401，小程序清除 Cookie 并回到登录页。

个人借阅、预约、收藏等接口不接收客户端传入的读者编号，而是从服务端 Session 获取当前读者，避免通过修改参数查看或操作他人数据。

### 6.2 查询和图书详情

1. 图书查询页调用 `GET /api/v1/books`。
2. 点击图书后调用 `GET /api/v1/books/{bookId}`。
3. 详情接口一次返回图书信息、收藏状态、平均评分和评论。
4. 页面根据接口结果展示借阅、预约、收藏和评论操作。

### 6.3 借阅和归还

1. 点击借阅后调用 `POST /api/v1/lends`。
2. API 从 Session 取得读者编号，调用原有 `LendService.lendBook()`。
3. 库存、信用分、借阅上限和其他规则继续由网页版已有业务层处理。
4. 归还调用 `POST /api/v1/lends/{bookId}/return`，同样复用原有业务逻辑。

### 6.4 预约、收藏和评论

- 预约：提交图书编号，由 `ReservationService` 处理排队。
- 收藏：新增或取消当前读者对图书的收藏。
- 评论：校验 1～5 分评分和评论内容后调用 `ReviewService`。

### 6.5 图书荐购

1. 读者在小程序填写书名、作者、出版社、ISBN 和理由。
2. `POST /api/v1/purchases` 调用原有 `PurchaseService` 写入数据库。
3. 管理员或馆员在网页版处理。
4. 读者在小程序重新进入页面即可看到审核状态和处理意见。

### 6.6 AI 阅读助手

小程序接口优先调用其他成员完成的 `AiController`。成员 E 没有修改 AI 核心算法、向量表或外部模型配置。

如果向量数据或外部 AI 服务暂时不可用，API 层提供基础降级：

- 问候语返回使用说明。
- 查询个人借阅和收藏时调用现有业务服务。
- 推荐请求优先使用已有推荐服务，失败时使用热门推荐。
- 找书请求降级为基础馆藏关键词查询。

降级的目的是防止小程序直接显示数据库异常，不代表替代成员 A 的 AI 实现。

## 7. 统一接口约定

### 7.1 基本约定

- 接口前缀：`/api/v1`
- 数据编码：UTF-8
- 写操作请求头：`Content-Type: application/json`
- 登录方式：服务端 `HttpSession`
- 会话标识：`JSESSIONID` Cookie
- 资源名称使用复数名词，资源编号放在路径中。

统一成功响应：

```json
{
  "code": 0,
  "message": "成功",
  "data": {}
}
```

统一失败响应：

```json
{
  "code": 400,
  "message": "缺少 bookId",
  "data": null
}
```

小程序应同时检查 HTTP 状态码和 JSON 中的 `code`。`code=0` 表示业务成功。

### 7.2 接口清单

| 方法 | 路径 | 登录 | 说明 |
|---|---|---:|---|
| POST | `/auth/login` | 否 | 读者登录 |
| POST | `/auth/register` | 否 | 读者注册 |
| POST | `/auth/logout` | 是 | 退出登录 |
| GET | `/me` | 是 | 当前读者和信用摘要 |
| GET | `/home` | 是 | 读者首页聚合数据 |
| GET | `/books` | 是 | 查询图书，支持 `keyword` |
| GET | `/books/{bookId}` | 是 | 图书详情、收藏和评论 |
| GET | `/lends` | 是 | 当前读者借阅记录 |
| POST | `/lends` | 是 | 借阅图书，JSON：`bookId` |
| POST | `/lends/{bookId}/return` | 是 | 归还图书 |
| GET | `/reservations` | 是 | 当前读者预约记录 |
| POST | `/reservations` | 是 | 预约图书，JSON：`bookId` |
| DELETE | `/reservations/{reservationId}` | 是 | 取消预约 |
| GET | `/announcements` | 是 | 当前角色可见公告 |
| GET | `/announcements/{announcementId}` | 是 | 公告详情 |
| GET | `/favorites` | 是 | 当前读者收藏 |
| POST | `/favorites` | 是 | 收藏图书，JSON：`bookId` |
| DELETE | `/favorites/{bookId}` | 是 | 取消收藏 |
| GET | `/books/{bookId}/reviews` | 是 | 图书评论 |
| POST | `/reviews` | 是 | 提交 `bookId`、`score`、`content` |
| GET | `/recommendations` | 是 | 个性化推荐，支持 `limit` |
| GET | `/rankings` | 是 | 榜单，支持 `type`、`limit` |
| GET | `/messages` | 是 | 消息列表，支持 `type` |
| POST | `/messages/read-all` | 是 | 全部标记已读 |
| POST | `/messages/{messageId}/read` | 是 | 单条标记已读 |
| DELETE | `/messages/{messageId}` | 是 | 删除本人消息 |
| GET | `/credit` | 是 | 信用、权益和变动记录 |
| GET | `/purchases` | 是 | 当前读者荐购记录 |
| POST | `/purchases` | 是 | 提交图书荐购 |
| DELETE | `/purchases/{suggestionId}` | 是 | 撤回待审核荐购 |
| GET | `/annual-reports` | 是 | 年度报告，支持 `year` |
| GET | `/profile` | 是 | 个人资料和兴趣画像 |
| PUT | `/profile` | 是 | 修改个人资料 |
| PUT | `/password` | 是 | 修改密码 |
| POST | `/ai/chat` | 是 | AI 阅读助手 |

完整 URL 示例：

```text
http://127.0.0.1:8081/api/v1/books?keyword=Java
```

### 7.3 典型请求示例

登录：

```http
POST /api/v1/auth/login
Content-Type: application/json

{"readerId":10000,"password":"123456"}
```

借阅：

```http
POST /api/v1/lends
Content-Type: application/json
Cookie: JSESSIONID=...

{"bookId":10001}
```

提交评论：

```http
POST /api/v1/reviews
Content-Type: application/json
Cookie: JSESSIONID=...

{"bookId":10001,"score":5,"content":"内容清楚，适合学习。"}
```

### 7.4 主要错误码

| `code` | 含义 |
|---:|---|
| 0 | 成功 |
| 400 | 请求参数不正确 |
| 401 | 未登录或会话失效 |
| 403 | 当前账号无权限 |
| 404 | 数据不存在 |
| 500 | 服务器处理异常 |
| 1001 | 登录失败 |
| 1002 | 注册失败 |
| 2001～2002 | 借阅或归还失败 |
| 3001～3002 | 预约或取消预约失败 |
| 4001～4002 | 消息操作失败 |
| 5001～5002 | 荐购操作失败 |
| 6001～6003 | 资料或密码修改失败 |
| 7001 | AI 助手失败 |

## 8. 关键函数设计

| 函数或模块 | 作用 |
|---|---|
| `request(options)` | 统一拼接基础地址、添加 JSON 请求头和 Cookie、保存新 Cookie、处理 401 |
| `showError(error)` | 把超时、域名校验、连接失败等错误转换成可理解的提示 |
| `clearSession()` | 清除本地 Cookie |
| `parseDate(value)` | 兼容秒级时间戳、毫秒级时间戳和日期字符串 |
| `formatDate(value)` | 输出 `yyyy-MM-dd` |
| `formatDateTime(value)` | 输出 `yyyy-MM-dd HH:mm` |
| `ApiResponse.ok/fail()` | 生成统一 JSON 响应 |
| `readerId(request)` | 只从 Session 取得当前读者身份 |
| `bookDetail()` | 聚合图书、收藏、评分和评论 |
| `home()` | 聚合读者主页需要的数据，减少移动端请求次数 |
| `requireOwnedMessage()` | 确认消息属于当前读者后才允许操作 |
| `annualReportData()` | 将数据库中的年度报告 JSON 字符串转换为数组 |
| `safeAiFallback()` | AI 异常时提供有限的馆藏和个人业务查询 |

## 9. 本地运行方法

从 GitHub 获取项目后的完整环境配置、数据库初始化和微信开发者工具导入流程，见 `weapp/README.md`。本节保留日常启动所需的简要步骤。

### 9.1 启动顺序

1. 启动本机采用的数据库运行环境（本项目脚本默认使用 WSL 2；如果自行使用 Docker 部署 openGauss，则启动 Docker Desktop）。
2. 确认 openGauss 正常监听 7654 端口。
3. 在项目根目录启动 Java Web 服务，端口为 `8081`。
4. 浏览器打开 `http://127.0.0.1:8081/login.html`，先确认网页版正常。
5. 微信开发者工具导入仓库中的 `weapp/` 目录。
6. 编译并进入小程序。

### 9.2 模拟器配置

开发者工具本机模拟器可以把 `weapp/app.js` 中的 `baseUrl` 设为：

```js
baseUrl: 'http://127.0.0.1:8081'
```

开发阶段需要在开发者工具中关闭合法域名校验。

### 9.3 真机调试配置

1. 手机和电脑连接同一 Wi-Fi。
2. 查询电脑当前局域网 IPv4 地址。
3. 把 `weapp/app.js` 的 `baseUrl` 改为：

```js
baseUrl: 'http://电脑局域网IP:8081'
```

4. Windows 防火墙允许 Java 服务监听局域网。
5. 手机浏览器先确认能访问 `http://电脑局域网IP:8081/login.html`。
6. 再从微信开发者工具进入真机调试。

电脑重启或切换网络后，局域网 IP 可能变化，需要重新检查。

## 10. 已完成的人工验证

开发过程中已经进行过以下人工验证：

- 网页版可正常启动和登录。
- 小程序读者登录正常。
- 小程序注册正常，曾成功生成读者账号 `10032`。
- 图书查询和详情可正常显示。
- 借阅、归还、预约、收藏和评论等基础业务能够调用网页版同一套数据。
- 出生日期、借阅日期和归还日期已增加时间戳兼容格式化。
- 个人资料、兴趣画像、信用和年度报告能够读取后端数据。
- AI 助手在后端依赖恢复后能够对话；接口层保留异常降级。
- 同一局域网内真机登录成功。

正式提交前仍建议按第 11 节重新完整回归一次。

## 11. 建议验收顺序

1. 登录、退出和重新登录。
2. 新读者注册，确认生成账号可以登录。
3. 图书查询、详情、借阅、归还和库存变化。
4. 预约、取消预约和排队状态。
5. 收藏、取消收藏、评分和评论。
6. 公告列表和公告详情。
7. 消息单条已读、全部已读和删除。
8. 图书荐购、查看状态和撤回。
9. 信用分、超期信息和借阅权益。
10. 个人资料保存、出生日期和兴趣画像。
11. 热门榜单、推荐图书和年度报告。
12. AI 问候、找书、推荐、借阅查询和收藏查询。
13. 会话失效后是否自动回到登录页。
14. 微信开发者工具模拟器和真机分别测试一次。

涉及借阅、归还、评论、删除消息和修改密码的测试会改变数据库数据，验收时应使用专门测试账号。

## 12. 已知限制和后续工作

### 12.1 当前属于开发测试版

当前后端地址是局域网 HTTP 地址，只能在同一网络内调试。它不满足微信正式发布要求。

正式上线前需要：

- 使用正式小程序 AppID。
- 确定个人、学校或其他组织主体。
- 完成小程序备案和必要的主体认证。
- 部署可持续运行的公网后端和数据库。
- 配置已备案 HTTPS 域名和微信服务器域名。
- 完善隐私政策、用户信息说明和数据安全措施。
- 提交微信审核，审核通过后再发布。

### 12.2 AI 功能依赖其他成员成果

AI 对话、向量检索和推荐质量由成员 A 负责的服务、模型配置和 `book_embedding` 数据决定。成员 E 只负责小程序入口、JSON 适配和有限降级，不应在后续维护时把降级逻辑误认为完整 AI 算法。

### 12.3 配置文件

- `weapp/app.js` 目前保存开发机局域网地址；换电脑或网络时需要修改。
- `weapp/project.private.config.json` 是个人开发工具配置，不应提交。
- 正式部署时，数据库密码、AI 密钥等敏感信息不得写入小程序前端或公开仓库。

### 12.4 微信搜索

开发版和真机调试版不能通过微信搜索。只有完成上传、审核和发布，并允许被搜索后，普通用户才可能搜索到。

## 13. 交接清单

后续接手人应确认：

- [ ] Java、Maven、Docker Desktop 和 openGauss 环境正常。
- [ ] 网页版在 8081 端口可以使用。
- [ ] `weapp/app.js` 指向当前可访问的后端。
- [ ] 登录后请求携带 `JSESSIONID`。
- [ ] 35 个 `/api/v1` 接口仍保持统一响应格式。
- [ ] 新接口继续使用 `/api/v1` 前缀和 RESTful 资源命名。
- [ ] 新增公开接口时同步检查 `PermissionInterceptor`。
- [ ] 不在小程序 Controller 中重复实现借阅、预约等业务规则。
- [ ] 不提交 `project.private.config.json`、日志、安装包和临时缓存。
- [ ] 正式发布前完成 HTTPS、域名、备案、隐私和安全检查。

## 14. 最终成果文件

成员 E 的正式交付范围为：

```text
src/main/java/com/library/controller/ApiController.java
src/main/java/com/library/controller/ApiResponse.java
src/main/java/com/library/interceptor/PermissionInterceptor.java（必要适配）
weapp/
docs/成员E微信小程序任务完成与交接文档.md
```

除上述范围外，其他成员完成的网页、Service、DAO、MyBatis、数据库和项目文档均不属于成员 E 的修改范围。
