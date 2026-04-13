# LibrarySystem

本项目是一个基于 `Spring MVC + MyBatis + JSP + openGauss` 的图书管理系统。

## 环境要求

- Ubuntu 22.04
- Java 11
- Maven 3.6+
- openGauss 6.x
- Tomcat 9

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
http://127.0.0.1:8080/login.html
```

公网部署时可直接访问：

```text
http://188.166.186.248:8080/login.html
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

# 项目文件结构
~~~
Java 代码层（后端）
目录：library

bean
实体对象层，和数据库表基本对应。
Admin.java：管理员实体
Book.java：图书实体
Lend.java：借还记录实体
ReaderCard.java：读者证账号实体
ReaderInfo.java：读者资料实体
package-info.java：包级说明注释
controller
控制器层（接收 HTTP 请求，返回页面或 JSON）。
BookController.java：图书查询、增删改、详情
LendController.java：借书、还书、借阅日志
LoginController.java：登录校验、主页跳转、修改密码
ReaderController.java：读者信息管理
WebConfig.java：MVC Java 配置补充（静态资源映射等）
package-info.java：包级说明注释
dao
DAO 层（直接与 MyBatis 映射语句对接）。
AdminDao.java：管理员数据访问
BookDao.java：图书数据访问
LendDao.java：借阅数据访问
ReaderCardDao.java：读者账号数据访问
ReaderInfoDao.java：读者资料数据访问
package-info.java：包级说明注释
service
Service 层（业务编排层，连接 Controller 和 DAO）。
BookService.java：图书业务
LendService.java：借还业务
LoginService.java：登录认证业务
ReaderCardService.java：读者账号业务
ReaderInfoService.java：读者资料业务
package-info.java：包级说明注释
资源与配置层
目录：resources

book-context.xml
Spring 根容器配置：加载数据源、MyBatis、DAO/Service 扫描。

db.properties
数据库连接参数（驱动、URL、用户名、密码）。

MyBatis
MyBatis SQL 映射文件目录。

admin.xml：管理员相关 SQL
book.xml：图书相关 SQL
lend.xml：借阅相关 SQL
readerCard.xml：读者账号相关 SQL
readerInfo.xml：读者资料相关 SQL
Web 层（前端资源 + MVC 入口）
目录：webapp

static
静态资源目录。
bootstrap.min.css：样式框架
img：图片资源
bootstrap.min.js：Bootstrap 脚本
jquery-3.2.1.js：jQuery
js.cookie.js：Cookie 处理库
WEB-INF
受保护目录（浏览器不能直接访问）。
web.xml：Web 应用总入口，注册 Spring 根容器和 DispatcherServlet
book-servlet.xml：Spring MVC 容器配置（扫描 controller、视图解析）
jsp：页面模板目录
JSP 页面职责
目录：jsp

index.jsp：登录页
404.jsp：404 页面
admin_main.jsp：管理员首页
admin_header.jsp：管理员公共头部
admin_books.jsp：管理员图书列表
admin_book_add.jsp：新增图书页
admin_book_edit.jsp：编辑图书页
admin_book_detail.jsp：图书详情页（管理员）
admin_readers.jsp：读者列表页
admin_reader_add.jsp：新增读者页
admin_reader_edit.jsp：编辑读者页
admin_lend_list.jsp：借还日志总览（管理员）
admin_repasswd.jsp：管理员改密页
reader_main.jsp：读者首页
reader_header.jsp：读者公共头部
reader_books.jsp：读者图书列表
reader_book_detail.jsp：图书详情页（读者）
reader_info.jsp：读者个人信息页
reader_info_edit.jsp：读者信息编辑页
reader_lend_list.jsp：读者借阅记录页
reader_repasswd.jsp：读者改密页
~~~
## New Feature: Batch Import / Export

Admin can now:

1. Batch import books by `CSV / XLS / XLSX` in `admin_books.html`
2. Batch import readers by `CSV / XLS / XLSX` in `allreaders.html`
3. Export lend records as CSV in `lendlist.html`

### Import File Columns

- Books: `name,author,publish,isbn,introduction,language,price,pubDate,classId,number`
- Readers: `name,sex,birth,address,reader_no,reader_type,password`

Sample templates:

- `templates/book_import_template.csv`
- `templates/reader_import_template.csv`
