# LibrarySystem 微信小程序运行说明

## 1. 目录说明

`weapp/` 是 LibrarySystem 的微信小程序客户端，与仓库中的 Java Web 后端放在同一个 Git 仓库中。

```text
LibrarySystem/
├─ src/                 Java 后端、网页版和 JSON API
├─ scripts/             数据库及 Web 服务启动脚本
├─ library_opengauss.sql
└─ weapp/               微信小程序客户端
```

这种组织方式是合理的：网页版和小程序是同一套图书管理系统的两个客户端，二者共用 Java Service、openGauss 数据库、读者账号和馆藏数据。接收项目时应下载整个 `LibrarySystem` 仓库，不能只下载 `weapp/`。

## 2. 运行关系

小程序不能单独工作，完整启动顺序是：

```text
openGauss 数据库
        ↓
Java Web 服务（8081）
        ↓
/api/v1 JSON API
        ↓
微信开发者工具中的 weapp
```

如果数据库或 Java 服务没有启动，小程序登录时会显示网络异常或连接失败。

## 3. 环境要求

### 3.1 后端环境

- Git
- Java 11
- Maven 3.6 或更高版本
- openGauss 6.x
- Windows 环境建议使用 WSL 2 和 Ubuntu 22.04
- Java Web 服务使用 8081 端口
- openGauss 默认使用 7654 端口

Redis 默认关闭，不影响基础功能。AI 阅读助手还需要有效的模型接口配置和对应的向量数据；没有配置时，其他基础功能仍可运行。

### 3.2 小程序环境

- 微信开发者工具
- 开发测试可使用测试号 AppID
- 不需要开通微信云开发
- 真机调试时，手机和电脑需要连接同一局域网

## 4. 从 GitHub 下载

使用 Git：

```powershell
git clone <仓库地址>
cd LibrarySystem
```

也可以从 GitHub 下载 ZIP 并解压，但后续同步代码时使用 Git 更方便。

下载完成后，先配置数据库和 Java 后端，不要直接打开小程序测试登录。

## 5. 下载后必须检查的配置

从 GitHub 下载项目后，不能完全照搬原开发电脑的本地配置。开始测试前，请逐项确认：

| 检查项 | 配置位置 | 需要做什么 |
|---|---|---|
| 数据库地址和账号 | `src/main/resources/db.properties` | 确认地址、端口、数据库名、用户名和密码与本机 openGauss 一致 |
| Java 服务端口 | `pom.xml` 和实际启动日志 | 默认应为 `8081` |
| 小程序后端地址 | `weapp/app.js` | 必须改成当前运行方式对应的地址 |
| 小程序 AppID | `weapp/project.config.json` 或导入界面 | 使用自己的测试号，或使用已授权的项目 AppID |
| 合法域名校验 | 微信开发者工具“详情/本地设置” | 本地调试时关闭，正式发布时必须恢复 |
| 手机网络 | 手机和电脑 | 真机局域网调试时必须连接同一 Wi-Fi |
| Windows 防火墙 | Windows 安全中心 | 允许 Java/Tomcat 通过 8081 端口接受局域网访问 |

最容易遗漏的是 `weapp/app.js`。仓库中的值可能仍是上一位开发者电脑的局域网地址，例如：

```js
baseUrl: 'http://192.168.0.109:8081'
```

这个地址只对原开发电脑所在的局域网有效。其他人下载后必须根据第 9 节修改，不能直接照抄使用。

## 6. 配置数据库

数据库连接配置位于：

```text
src/main/resources/db.properties
```

仓库默认配置为：

```properties
jdbc.url=jdbc:postgresql://127.0.0.1:7654/library_system
jdbc.username=library_app
```

如果接收人的数据库地址、端口、数据库名或用户不同，需要修改该文件。

### 6.1 Windows + WSL 环境

仓库中的 Windows 脚本默认使用：

- WSL 发行版：`Ubuntu-22.04`
- openGauss 安装目录：`/usr/opengauss`
- 数据目录：`/var/lib/opengauss/data`
- 数据库端口：`7654`

启动已经初始化好的数据库：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\windows-start-db.ps1
```

也可以双击：

```text
scripts/windows-start-db.cmd
```

### 6.2 仅在全新数据库首次初始化

全新环境第一次运行时，可以执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\windows-init-db.ps1
```

重要警告：初始化脚本会删除并重建部分业务表。已有测试数据或正式数据时不要重复执行；如确实需要重新初始化，必须先备份数据库。

Linux/Ubuntu 环境可参考仓库根目录的 `README.md`，使用：

```bash
./scripts/init_opengauss.sh
```

该脚本同样只应用于新环境初始化。

## 7. 配置 Java 和 Maven

在终端检查：

```powershell
java -version
mvn -version
```

应能看到 Java 11 和 Maven 版本信息。

仓库的 Windows 脚本支持把开发工具放在根目录的 `.devtools/` 中，但该目录不会上传 GitHub。接收人有两种选择：

1. 在系统中正常安装 Java 11 和 Maven，并配置 `JAVA_HOME` 和 `Path`。
2. 自行准备 `.devtools/`，使其目录结构与 `scripts/windows-env.ps1` 一致。

通常推荐第一种方式，环境更容易理解和维护。

## 8. 启动 Java Web 服务

确认数据库已经启动后，在仓库根目录运行：

```powershell
mvn org.apache.tomcat.maven:tomcat7-maven-plugin:2.2:run -DskipTests
```

如果已经按照本项目的 `.devtools/` 结构准备好本地工具，也可以运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\windows-start-web.ps1
```

或者双击：

```text
scripts/windows-start-web.cmd
```

启动后先用浏览器访问：

```text
http://127.0.0.1:8081/login.html
```

只有网页版可以正常登录后，才继续配置小程序。

如果 8081 端口已被占用，需要先关闭占用端口的旧 Java/Tomcat 进程，或者统一修改后端端口和小程序基础地址。

## 9. 配置小程序后端地址

小程序请求地址位于：

```text
weapp/app.js
```

打开该文件后，只修改 `globalData` 中的 `baseUrl`。不要修改 Cookie 处理代码。

### 9.1 开发者工具模拟器

仅使用电脑上的模拟器时，可以设置为：

```js
baseUrl: 'http://127.0.0.1:8081'
```

### 9.2 手机真机调试

真机不能把 `127.0.0.1` 当作电脑。需要查询电脑局域网 IPv4 地址：

```powershell
ipconfig
```

`ipconfig` 可能显示多个 IPv4 地址。应选择当前正在联网的“无线局域网适配器 WLAN”下面的 IPv4 地址，不要选择：

- `vEthernet (WSL)`
- Docker、Hyper-V 或其他虚拟网卡
- 已断开连接的以太网适配器
- `127.0.0.1`

假设电脑地址是 `192.168.1.20`，则改为：

```js
baseUrl: 'http://192.168.1.20:8081'
```

同时确认：

- 手机和电脑连接同一 Wi-Fi。
- Windows 防火墙允许 Java/Tomcat 接收局域网连接。
- 手机浏览器能访问 `http://192.168.1.20:8081/login.html`。
- 电脑重启、切换 Wi-Fi 后重新检查 IP。

### 9.3 修改地址后必须重新编译

修改 `weapp/app.js` 后：

1. 保存文件。
2. 回到微信开发者工具点击“编译”。
3. 如果正在使用真机调试，结束旧调试并重新进入真机调试。
4. 如果使用预览二维码，重新生成二维码并扫码。

旧的真机调试会话或二维码可能仍使用修改前的地址。

### 9.4 不同网络不能直接使用局域网地址

`192.168.x.x`、`10.x.x.x` 和 `172.16.x.x～172.31.x.x` 都属于局域网地址。只有手机和电脑处于同一可互相访问的网络时才能使用。

如果老师、组长和开发电脑不在同一网络，不能直接使用上述地址。此时需要使用公网 HTTPS 后端、合规的内网穿透地址或临时云服务器，并同步修改 `baseUrl`。单独发送预览二维码不能解决后端网络不可达的问题。

## 10. 导入微信开发者工具

1. 打开微信开发者工具。
2. 选择“导入项目”。
3. 项目目录选择仓库中的 `LibrarySystem/weapp`。
4. 开发测试选择测试号或组内提供的开发 AppID。
5. 后端服务选择“不使用云服务”。
6. 完成导入后点击“编译”。
7. 在“详情/本地设置”中勾选“不校验合法域名、web-view、TLS 版本以及 HTTPS 证书”。

关闭合法域名校验只适用于本地开发，正式发布时不能依赖此选项。

如果导入时提示没有当前 AppID 的开发权限，可以：

1. 在导入界面换成自己的测试号 AppID；或者
2. 请小程序管理员将自己的微信号添加为项目成员/开发成员后重新登录开发者工具。

AppID 是项目标识，不是登录账号。仅知道 AppID 并不代表拥有该项目的开发权限。

## 11. 推荐测试顺序

1. 浏览器确认网页版正常。
2. 小程序账号密码登录。
3. 读者注册并使用新账号登录。
4. 图书查询和图书详情。
5. 借阅、归还和借阅记录。
6. 预约、取消预约和收藏。
7. 评论评分、热门榜单和推荐。
8. 公告、消息、荐购和信用。
9. 个人资料、日期显示和年度报告。
10. AI 阅读助手。

借阅、归还、评论、删除消息和修改密码会改变数据库数据，建议使用专门测试账号。

## 12. 常见问题

### 12.1 登录显示“网络异常”

依次检查：

1. openGauss 是否启动。
2. Java 服务是否监听 8081。
3. `weapp/app.js` 的 IP 是否正确。
4. 手机与电脑是否在同一局域网。
5. 手机浏览器是否能访问网页版。
6. 防火墙是否允许访问。

### 12.2 提示“请求地址未通过域名校验”

本地开发时，在微信开发者工具中关闭合法域名校验，然后重新编译或重新进入真机调试。

### 12.3 模拟器可以登录，手机不能登录

最常见原因是 `baseUrl` 仍然使用 `127.0.0.1`。真机必须使用电脑的局域网 IPv4 地址。

### 12.4 AI 助手没有结果

先确认基础馆藏查询正常。AI 功能还依赖：

- `src/main/resources/ai.properties` 中的有效接口配置。
- 成员 A 负责的 AI 服务。
- `book_embedding` 等向量数据。

不得把真实 API Key 写入小程序代码或上传到公开仓库。

### 12.5 微信开发者工具基础库下载失败

通常是微信开发者工具网络、代理或缓存问题，不代表本项目代码损坏。可以切换已有基础库版本、检查代理后重试，必要时再重装开发者工具。

## 13. 正式发布说明

当前项目是开发测试版，不能直接通过微信搜索。

正式发布至少需要：

- 正式小程序 AppID 和合适的主体。
- 小程序备案及必要的主体认证。
- 已备案的 HTTPS 域名。
- 可公网持续访问的 Java 后端和数据库。
- 在微信公众平台配置服务器域名。
- 隐私政策、用户数据说明和安全检查。
- 上传代码、提交微信审核并在通过后发布。

正式环境不能继续使用局域网 IP、HTTP 地址或“关闭合法域名校验”。

## 14. 不应提交的本地文件

以下内容属于个人环境或临时文件，不应上传 GitHub：

- `weapp/project.private.config.json`
- `.devtools/`
- 编译目录 `target/`
- 日志、安装包、压缩包和缓存
- 包含真实密码或 API Key 的个人配置

项目公共配置、页面代码和本说明文档可以正常随 `weapp/` 一起提交。
