# LibrarySystem - 图书管理系统

## 项目概述

基于 Spring MVC + MyBatis + openGauss 的图书馆管理系统，支持读者借阅、预约排队、信用分体系、馆员管理等功能。

## 技术栈

- **后端**: Spring MVC 5.x + MyBatis
- **数据库**: openGauss (PostgreSQL 兼容)
- **前端**: JSP + Bootstrap + jQuery
- **构建**: Maven WAR

## 常用命令

```bash
make build      # Maven 构建 WAR
make deploy     # 部署到 Tomcat
make restart    # 重启 Tomcat
make logs       # 查看日志
```

## 核心模块

### 1. 预约排队系统 (book_reservation)

预约功能存在以下问题及修复方案：

---


