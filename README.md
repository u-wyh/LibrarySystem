# LibrarySystem

基于 `Spring MVC + MyBatis + JSP + openGauss + Redis + LLM` 的智慧图书管理系统，深度融合 AI Agent 与图书馆业务场景。

## 演示路线

用本地初始化数据库启动系统，依次展示读者检索馆藏、查看图书、发起预约，以及管理员查看业务记录。需要单独配置的 AI 助手可以在完成基本借阅流程后演示。数据库使用 openGauss，完整环境要求与启动步骤见下方说明。

| 位置 | 内容 |
| --- | --- |
| [src/main/java/](src/main/java/) | Java 后端与业务逻辑 |
| [src/main/webapp/](src/main/webapp/) | Web 页面与静态资源 |
| [scripts/](scripts/) · [pom.xml](pom.xml) | 本地构建、部署与维护入口 |
| [初始化 SQL](library_opengauss.sql) | 本地初始化数据库脚本 |
| [weapp/](weapp/README.md) | 微信小程序配套前端与运行说明 |
| [docs/](docs/) · [Report/](Report/) | 系统技术记录与课程报告 |

![读者端功能图](preview/1.png)

## 核心特色

### 🤖 AI 智能助手（ReAct Agent）

内置基于 **LLM Tool Calling + ReAct 循环** 的 AI Agent，读者可通过自然语言完成所有图书操作：

| 能力 | 说明 |
|---|---|
| **智能搜索** | 语义级向量检索，理解自然查询意图（如"帮我找一本操作系统入门书"）|
| **借书/还书** | 直接说"帮我借《XXX》"或"还《XXX》"，自动完成 |
| **收藏管理** | "收藏这本书"或"查看我的收藏" |
| **借阅查询** | "我借了哪些书"、"看看我的借阅" |
| **图书荐购** | "建议购买《XXX》"— 自动联网搜索补全作者/ISBN/出版社信息 |
| **个性化推荐** | "有什么好看的推荐？"— 基于借阅历史与行为画像生成 |
| **联网查询** | 查询图书详情时自动联网获取豆瓣/百度百科等站信息 |

> **高可用设计**：AI 服务不可用时，自动 **无缝降级** 到规则匹配模式，核心功能（借/还/搜/推荐）仍可正常使用。

### 📊 个性化图书推荐

基于读者 **借阅历史 + 收藏 + 评分 + 图书分类** 的多维行为数据，生成个性化书单推荐。

### 🧠 语义向量检索

使用文本嵌入（Embedding）技术实现语义级图书搜索，即使查询词与书名不完全匹配，也能找到最相关的馆藏图书。

### 📚 读者信用积分系统

完整的信用管理体系：操作扣分、信用查询、历史记录追踪，培养读者良好借阅习惯。

### 📅 年度阅读报告

自动为每位读者生成年度阅读统计报告（借阅量、偏好分类、阅读趋势等）。

### 📈 统计分析面板

图书馆运营数据可视化：馆藏统计、借阅趋势、读者活跃度等，支持馆长和管理员多维度数据分析。

### 🏆 图书排行榜

基于借阅次数、评分、收藏量等多维度生成图书热度排行榜。

### ⭐ 图书评分与书评

读者可对图书打分、撰写书评，管理员审核后展示。

### 📋 图书预约

热门图书被借出时，读者可预约排队，图书归还后自动通知。

### 📢 消息与通知系统

- **公告管理**：图书馆公告发布、展示
- **消息系统**：馆员向读者发送催还、通知等消息
- **通知推送**：逾期提醒、预约到馆通知等

### 👥 多角色权限体系

**四种角色**：超级管理员、馆员、读者、馆长。基于角色-权限的细粒度访问控制。

### 📥 批量导入/导出

| 操作 | 支持格式 | 说明 |
|---|---|---|
| 批量导入图书 | CSV / XLS / XLSX | 含模板文件 |
| 批量导入读者 | CSV / XLS / XLSX | 含模板文件 |
| 批量注册读者资格 | CSV | 含模板文件 |
| 导出借阅记录 | CSV | 管理员视角 |

### 🛡 其他特色

- **Redis 缓存**：热点数据缓存，提升响应速度
- **存储过程与触发器**：关键业务逻辑由数据库层保障一致性
- **系统操作日志**：全链路审计日志追踪
- **数据备份**：管理端一键数据库备份
- **用户行为分析**：追踪读者行为，构建阅读画像
- **读者资格注册**：支持批量注册读者资格
- **拦截器链**：信用拦截、权限拦截、网络访问控制

## 环境要求

- Ubuntu 22.04
- Java 11
- Maven 3.6+
- openGauss 6.x
- Tomcat 9
- Redis 6.x+（可选，用于缓存加速）
- LLM API Key（可选，用于 AI Agent 功能）

## openGauss 初始化

安装 openGauss：

```bash
sudo add-apt-repository ppa:opengauss/opengauss
sudo apt update
sudo apt install -y opengauss
```

一键初始化数据库：

```bash
./scripts/init_opengauss.sh
```

默认会创建并初始化以下对象：

- 数据库：`library_system`
- 应用用户：`library_app`
- 初始化脚本：[library_opengauss.sql](./library_opengauss.sql)

## 构建与部署

安装 Tomcat：

```bash
sudo apt install -y tomcat9
```

一键构建并部署到 Tomcat 根路径：

```bash
./scripts/deploy_tomcat9.sh
```

部署完成后访问：

```text
http://127.0.0.1:8081/login.html
```

公网部署时可直接访问：

```text
http://188.166.186.248:8081/login.html
```

## 运维命令

重启 Tomcat：

```bash
sudo systemctl restart tomcat9
```

查看 Tomcat 日志：

```bash
sudo journalctl -u tomcat9 -n 200 --no-pager
```

查看 openGauss 状态：

```bash
sudo systemctl status opengauss
```

查看端口监听：

```bash
ss -ltnp | rg ':8080|:7654'
```
