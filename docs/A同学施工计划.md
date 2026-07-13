# A 同学施工计划 —— AI 与推荐算法

> 负责人：A 同学
> 核心关键词：Embedding、LLM、推荐系统
> 对应功能：功能 7（智能语义搜索）、功能 8（个性化图书推荐）、功能 9（用户兴趣画像）、功能 10（图书推荐理由生成）、功能 11（AI 阅读助手）

---

## 一、技术选型

| 层面 | 选型 | 说明 |
|:----|:-----|:------|
| **LLM API** | 硅基流动 SiliconFlow / DeepSeek | 中文好、价格低、有免费额度 |
| **Embedding API** | 硅基流动 `BAAI/bge-m3` | 768 维向量，HTTP 调用，免费 |
| **向量存储** | openGauss `book_embedding` 表（FLOAT8[]） | 不到 200 本书，内存遍历即可 |
| **相似度计算** | Java 内存中余弦相似度 | 200 本书 < 10ms |
| **AI 降级** | LLM/Embedding 不可用时降级为 SQL LIKE | 保证功能不崩 |

---

## 二、开发顺序

```
第一阶段（P0 — 不依赖任何人，立即开工）
├── 11. AI 阅读助手         ← 最先做，跑通 AI 链路
└── 7.  智能语义搜索        ← 紧接着叠加 Embedding

第二阶段（P1 — 依赖数据，需协调 B 同学）
├── 8.  个性化图书推荐
├── 9.  用户兴趣画像
└── 10. 图书推荐理由生成
```

---

## 三、第一阶段：AI 阅读助手（功能 11）

### 3.1 核心逻辑

```
读者输入 "我想学操作系统"
  → 调 LLM API 做意图理解 + 关键词提取
  → LLM 返回结构化关键词
  → 拿关键词去 book_info 做多字段模糊搜索（书名 + 简介 + 作者）
  → 返回图书列表 + AI 生成的推荐理由
```

### 3.2 接口

| 方法 | 路由 | 说明 |
|:----|:-----|:------|
| `POST` | `/ai/chat` | 读者输入自然语言 → 返回匹配图书列表 |

请求体：
```json
{
  "message": "我想学习操作系统"
}
```

响应：
```json
{
  "books": [
    {
      "bookId": 1,
      "name": "操作系统概念",
      "author": "Abraham Silberschatz",
      "reason": "这本书是操作系统领域的经典教材，适合入门学习"
    }
  ]
}
```

### 3.3 新增文件

| 层面 | 文件 | 说明 |
|:----|:-----|:------|
| 🧪 | `util/AiClientUtil.java` | HTTP 请求封装，调用 LLM API，含重试/超时/降级 |
| ⚙️ | `service/AiService.java` | AI 阅读助手核心逻辑：意图理解 → 关键词提取 → 图书匹配 |
| 🎮 | `controller/AiController.java` | `POST /ai/chat` 接口 |
| 🖥️ | `reader_ai_chat.jsp` | 聊天式输入界面（输入框 + 发送按钮 + 结果展示） |
| 🗄️ | `src/main/resources/ai.properties` | API Key、Endpoint 等配置 |
| 🔐 | `PermissionInterceptor.java` | 注册 `/ai/chat` 到权限映射 |

### 3.4 兜底方案

| 异常场景 | 处理方式 |
|:---------|:---------|
| LLM API 超时/报错 | 降级为拿用户原词做 SQL LIKE 搜索 |
| 搜索无结果 | 返回友好提示："暂未找到匹配图书，请尝试换个说法" |

---

## 四、第一阶段：智能语义搜索（功能 7）

### 4.1 核心逻辑

```
读者输入 "推荐人工智能入门书籍"
  → 调 Embedding API 将输入转向量
  → 与 book_embedding 表中所有图书向量算余弦相似度
  → 排序取 Top 20
  → 返回图书列表（按相关性从高到低）
```

### 4.2 接口

| 方法 | 路由 | 说明 |
|:----|:-----|:------|
| `GET` | `/ai/search` | 自然语言搜索图书 |

参数：
```
?q=我想学习操作系统
```

响应：
```json
{
  "books": [
    { "bookId": 1, "name": "操作系统概念", "author": "...", "score": 0.92 },
    { "bookId": 2, "name": "现代操作系统", "author": "...", "score": 0.87 }
  ]
}
```

### 4.3 新增文件

| 层面 | 文件 | 说明 |
|:----|:-----|:------|
| 🧪 | `util/EmbeddingUtil.java` | 调 Embedding API → 得到向量；余弦相似度计算 |
| ⚙️ | `service/EmbeddingService.java` | 向量生成、批量初始化、向量检索 |
| 🗄️ | `bean/BookEmbedding.java` | 图书向量实体 |
| 🗄️ | `dao/BookEmbeddingDao.java` | book_embedding 表增删改查 |
| 🗺️ | `MyBatis/bookEmbedding.xml` | MyBatis Mapper |
| 🖥️ | 改造 `reader_books.jsp` | 搜索框增加"智能搜索"模式切换 |
| 🔐 | `PermissionInterceptor.java` | 注册 `/ai/search` 到权限映射 |

### 4.4 Embedding 初始化流程

```sql
-- book_embedding 建表（合并在 SQL 中）
CREATE TABLE book_embedding (
    book_id    BIGINT PRIMARY KEY REFERENCES book_info(book_id) ON DELETE CASCADE,
    embedding  FLOAT8[] NOT NULL,
    updated_at TIMESTAMP DEFAULT current_timestamp
);
```

启动时执行一次（由 `EmbeddingService` 提供方法）：
```
遍历 book_info 全部图书
  → 拼接文本：书名 + 简介 + 作者 + 分类名
  → 调 Embedding API 得到 768 维向量
  → 存到 book_embedding 表
  → 限速 200ms/本（避免 API 限流）
```

**后续维护**：
- 管理员新增图书时 → `BookController.addBookDo()` 中同步生成向量
- 管理员编辑图书时 → `BookController.bookEditDo()` 中同步更新向量

### 4.5 兜底方案

| 异常场景 | 处理方式 |
|:---------|:---------|
| Embedding API 超时/报错 | 降级为 LLM 提取关键词 + SQL LIKE |
| LLM 也不行 | 降级为原始 SQL LIKE 搜索，按原样匹配 |
| 向量表为空 | 降级为普通搜索 |

---

## 五、第二阶段：个性化图书推荐（功能 8）

### 5.1 核心逻辑

```
读者的借阅历史 + 收藏 + 评分
  → 汇总成读者的"兴趣向量"（借过的书的 Embedding 平均值）
  → 从书库中找最相似的 Top N（排除已借过的）
  → 按热度 + 新书 做加权排序
  → 为每本生成推荐理由
```

### 5.2 冷启动策略

| 读者类型 | 推荐策略 |
|:---------|:---------|
| **新读者**（无任何行为） | 全站热门图书榜（借阅量排序） |
| **有借阅记录** | 按借阅分类偏好推荐同类图书 |
| **有收藏/评分** | 综合行为 Embedding 推荐 |

### 5.3 接口

| 方法 | 路由 | 说明 |
|:----|:-----|:------|
| `GET` | `/recommend` | 获取读者的个性化推荐列表 |

响应：
```json
{
  "recommends": [
    {
      "book": { "bookId": 1, "name": "...", "author": "..." },
      "reason": "你最近借阅了计算机类图书，因此推荐本书",
      "score": 0.91
    }
  ]
}
```

### 5.4 新增文件

| 层面 | 文件 | 说明 |
|:----|:-----|:------|
| ⚙️ | `service/RecommendService.java` | 推荐算法核心：兴趣向量计算、相似度排序、冷启动 |
| 🎮 | `controller/RecommendController.java` | `GET /recommend` 接口 |
| 🖥️ | 改造 `reader_main.jsp` | 替换左侧推荐面板为个性化推荐 + 理由 |

---

## 六、第二阶段：用户兴趣画像（功能 9）

### 6.1 统计维度

```
┌─ 偏好分类    ：文学 40% | 科技 30% | 社科 20% | 艺术 10%
├─ 常借作者    ：刘慈欣(3本)、余华(2本)
├─ 借阅频率    ：每月 2.5 本
├─ 活跃程度    ：活跃（近30天有借阅）
├─ 信用等级    ：正常（信用分 85）
└─ 年度阅读量  ：已借 15 本
```

### 6.2 接口

| 方法 | 路由 | 说明 |
|:----|:-----|:------|
| `GET` | `/profile` | 获取当前读者的兴趣画像 |

### 6.3 新增文件

| 层面 | 文件 | 说明 |
|:----|:-----|:------|
| 🗄️ | `bean/UserProfile.java` | 用户画像实体 |
| 🗄️ | `bean/UserBehavior.java` | 行为记录实体 |
| 🗄️ | `dao/UserProfileDao.java` | 画像 CRUD |
| 🗄️ | `dao/UserBehaviorDao.java` | 行为记录 CRUD |
| 🗺️ | `MyBatis/userProfile.xml` | MyBatis Mapper |
| 🗺️ | `MyBatis/userBehavior.xml` | MyBatis Mapper |
| ⚙️ | `service/ProfileService.java` | 画像统计逻辑 |
| 🎮 | `controller/ProfileController.java` | `/profile` 接口 |
| 🖥️ | `reader_profile.jsp` | 画像展示页面（图表 + 数据卡片） |
| 🔐 | `PermissionInterceptor.java` | 注册新 URL |

### 6.4 行为数据采集（埋点）

在现有流程中埋入 `user_behavior` 记录：

| 行为类型 | 埋点位置 |
|:---------|:---------|
| `BORROW` | `LendController.lendbook()` — 借书时 |
| `SEARCH` | `BookController.queryBook()` — 搜索时 |
| `VIEW` | `BookController.readerBookDetail()` — 查看详情时 |
| `FAVORITE` | 待 B 同学实现收藏功能后联动 |
| `REVIEW` | 待 B 同学实现评论功能后联动 |

> 与 B 同学协调：这些行为数据会存入 `user_behavior` 表，双方共用。

---

## 七、第二阶段：图书推荐理由生成（功能 10）

### 7.1 核心逻辑

在个性化推荐的基础上，为每本推荐图书生成理由。不依赖 LLM（避免延迟），使用模板：

| 推荐依据 | 推荐理由模板 |
|:---------|:-------------|
| **分类匹配** | "你最近借阅了「{分类名}」类图书，因此推荐本书" |
| **作者匹配** | "你读过{作者}的《{书名}》，该作者的另一作品" |
| **热门** | "本书是图书馆当前最热门的图书之一" |
| **新书上架** | "本书是新上架图书，快来抢先阅读" |
| **无数据（冷启动）** | "图书馆精选推荐" |

### 7.2 新增/修改文件

| 文件 | 说明 |
|:----|:------|
| `service/RecommendService.java` | 推荐理由生成逻辑（合并到现有类中） |
| `reader_main.jsp` | 推荐列表展示推荐理由 |

---

## 八、数据库变更汇总

### 8.1 新增表

| 表名 | 用途 | 字段 |
|:----|:-----|:------|
| `book_embedding` | 图书向量 | book_id, embedding(FLOAT8[]), updated_at |
| `user_profile` | 用户画像 | reader_id, prefer_categories(JSON), prefer_authors(JSON), total_borrowed, total_favorites, total_reviews, active_level, updated_at |
| `user_behavior` | 行为记录 | behavior_id, reader_id, book_id, behavior_type, detail, create_date |

### 8.2 建表 SQL

```sql
-- ===== A同学 2026-07 新增 =====

-- 图书向量表
CREATE TABLE book_embedding (
    book_id    BIGINT PRIMARY KEY REFERENCES book_info(book_id) ON DELETE CASCADE,
    embedding  FLOAT8[] NOT NULL,
    updated_at TIMESTAMP DEFAULT current_timestamp
);

-- 用户画像表
CREATE TABLE user_profile (
    reader_id         BIGINT PRIMARY KEY REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    prefer_categories TEXT,
    prefer_authors    TEXT,
    total_borrowed    INT DEFAULT 0,
    total_favorites   INT DEFAULT 0,
    total_reviews     INT DEFAULT 0,
    active_level      VARCHAR(16) DEFAULT '普通',
    updated_at        TIMESTAMP DEFAULT current_timestamp
);

-- 用户行为记录表
CREATE TABLE user_behavior (
    behavior_id   BIGSERIAL PRIMARY KEY,
    reader_id     BIGINT NOT NULL REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    book_id       BIGINT REFERENCES book_info(book_id) ON DELETE SET NULL,
    behavior_type VARCHAR(32) NOT NULL,
    detail        TEXT,
    create_date   TIMESTAMP DEFAULT current_timestamp
);

CREATE INDEX idx_behavior_reader ON user_behavior(reader_id);
CREATE INDEX idx_behavior_type ON user_behavior(behavior_type);
CREATE INDEX idx_behavior_date ON user_behavior(create_date);
```

---

## 九、权限注册

所有新增 URL 需在 `PermissionInterceptor.java` 的 `URL_PERMISSION_MAP` 中注册：

```java
// AI 功能
URL_PERMISSION_MAP.put("ai:chat", Arrays.asList(
    "/ai/chat"
));

URL_PERMISSION_MAP.put("ai:search", Arrays.asList(
    "/ai/search"
));

URL_PERMISSION_MAP.put("recommend:view", Arrays.asList(
    "/recommend",
    "/profile"
));
```

---

## 十、新增/修改文件清单

### 第一阶段

```
src/main/java/com/library/
├── util/
│   ├── AiClientUtil.java          ★ 新增 — LLM API 调用
│   └── EmbeddingUtil.java         ★ 新增 — Embedding API + 余弦相似度
├── service/
│   ├── AiService.java             ★ 新增 — AI 阅读助手逻辑
│   └── EmbeddingService.java      ★ 新增 — 向量生成与检索
├── dao/
│   └── BookEmbeddingDao.java      ★ 新增 — 向量表 DAO
├── bean/
│   └── BookEmbedding.java         ★ 新增 — 向量实体
├── controller/
│   └── AiController.java          ★ 新增 — POST /ai/chat, GET /ai/search
└── interceptor/
    └── PermissionInterceptor.java ✎ 修改 — 注册新 URL

src/main/resources/
├── MyBatis/bookEmbedding.xml      ★ 新增 — MyBatis Mapper
└── ai.properties                  ★ 新增 — LLM 配置

src/main/webapp/WEB-INF/jsp/
├── reader_ai_chat.jsp             ★ 新增 — AI 阅读助手页面
└── reader_books.jsp               ✎ 修改 — 增加智能搜索模式
```

### 第二阶段

```
src/main/java/com/library/
├── service/
│   ├── RecommendService.java      ★ 新增 — 推荐算法
│   └── ProfileService.java        ★ 新增 — 画像统计
├── dao/
│   ├── UserProfileDao.java        ★ 新增
│   └── UserBehaviorDao.java       ★ 新增
├── bean/
│   ├── UserProfile.java           ★ 新增
│   └── UserBehavior.java          ★ 新增
├── controller/
│   ├── RecommendController.java   ★ 新增 — GET /recommend
│   └── ProfileController.java     ★ 新增 — GET /profile
└── interceptor/
    └── PermissionInterceptor.java ✎ 修改 — 注册新 URL

src/main/resources/MyBatis/
├── userProfile.xml                ★ 新增
└── userBehavior.xml               ★ 新增

src/main/webapp/WEB-INF/jsp/
├── reader_profile.jsp             ★ 新增 — 画像展示
└── reader_main.jsp                ✎ 修改 — 替换推荐面板
```

---

## 十一、依赖关系

```
依赖                  AI 阅读助手      智能语义搜索     个性化推荐      兴趣画像
                    ───────────      ──────────     ──────────     ──────
需要 LLM API             ✅              ✅               ❌            ❌
需要 Embedding API       ❌              ✅               ✅            ❌
需要 user_behavior 数据   ❌              ❌               ✅            ✅
需要 B 同学收藏功能         ❌              ❌               ⚠️ 可选        ❌
需要 B 同学评论功能         ❌              ❌               ⚠️ 可选        ❌
```

> ✅ = 需要  ❌ = 不需要  ⚠️ = 有更好，没有也能工作

---

## 十二、验收标准

### 功能 11 — AI 阅读助手
- [ ] 读者输入自然语言，返回匹配的系统已有图书
- [ ] 推荐结果至少包含书名、作者
- [ ] AI 接口失败时有兜底提示
- [ ] 推荐图书必须是数据库中存在的

### 功能 7 — 智能语义搜索
- [ ] 搜索框支持自然语言输入
- [ ] 搜索结果匹配书名、简介、作者
- [ ] 搜索"我想学习操作系统"能返回操作系统相关图书
- [ ] 相关性高的图书排在前面

### 功能 8 — 个性化图书推荐
- [ ] 不同读者看到不同的推荐
- [ ] 已借过的书不反复推荐
- [ ] 新读者展示热门图书（冷启动）
- [ ] 推荐结果可点击进入详情

### 功能 9 — 用户兴趣画像
- [ ] 展示常借分类、借阅次数
- [ ] 展示活跃程度
- [ ] 无数据时有空状态提示

### 功能 10 — 推荐理由生成
- [ ] 每本推荐图书都有推荐理由
- [ ] 理由与读者行为相关，非固定文案
