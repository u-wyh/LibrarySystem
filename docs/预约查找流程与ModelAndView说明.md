# 预约查找流程与 ModelAndView 说明

## 1. 点击「📌 查找可预约图书」后发生什么

在「我的预约」页面中，按钮链接为：

```jsp
<a href="${pageContext.request.contextPath}/reader_books.html?mode=reserve" ...>
    📌 查找可预约图书
</a>
```

位置：

```text
src/main/webapp/WEB-INF/jsp/reader_reservation.jsp:45
```

点击后，浏览器会请求：

```text
/reader_books.html?mode=reserve
```

后端由 `BookController.readerBooks()` 接收该请求：

```java
@RequestMapping("/reader_books.html")
public ModelAndView readerBooks(HttpServletRequest request,
                                @RequestParam(value = "mode", required = false) String mode) {
    ArrayList<Book> books = bookService.getAllBooks();
    ModelAndView modelAndView = new ModelAndView("reader_books");
    modelAndView.addObject("books", books);
    if ("reserve".equals(mode)) {
        modelAndView.addObject("mode", "reserve");
    }
    appendMyLendList(modelAndView, request);
    return modelAndView;
}
```

位置：

```text
src/main/java/com/library/controller/BookController.java:228
```

该方法会：

1. 查询全部图书列表；
2. 创建 `ModelAndView("reader_books")`，指定渲染 `reader_books.jsp`；
3. 如果 URL 中有 `mode=reserve`，则向页面模型中放入 `mode=reserve`；
4. 返回页面。

进入读者图书列表页后，页面会根据 `mode` 切换为预约查找上下文：

- 页面标题变为「📌 查找可预约图书」；
- 搜索表单会保留 `mode=reserve`，搜索后仍处在预约查找模式；
- 页面会显示提示：借出图书可点击「预约」排队，有在馆副本的图书可直接借阅；
- 操作列中：
  - `book.number > 0`：显示「在馆」；
  - `book.number == 0`：显示「预约」按钮。

相关代码位置：

```text
src/main/webapp/WEB-INF/jsp/reader_books.jsp:200
src/main/webapp/WEB-INF/jsp/reader_books.jsp:209
src/main/webapp/WEB-INF/jsp/reader_books.jsp:250
src/main/webapp/WEB-INF/jsp/reader_books.jsp:320
```

> 注意：该页面不是只列出无库存图书，而是列出全部图书，并根据库存数量决定显示「在馆」或「预约」。

---

## 2. 从 `mode=reserve` 到标题变化的链路

标题变化不是后端直接拼接 HTML，而是通过 Spring MVC 模型传递参数，再由 JSP 条件渲染完成。

完整链路如下：

```text
点击「📌 查找可预约图书」
  ↓
GET /reader_books.html?mode=reserve
  ↓
BookController.readerBooks()
  ↓
modelAndView.addObject("mode", "reserve")
  ↓
返回 ModelAndView("reader_books")
  ↓
视图解析器找到 reader_books.jsp
  ↓
JSP 判断 ${mode == 'reserve'}
  ↓
显示「📌 查找可预约图书」
```

后端接收参数：

```java
@RequestParam(value = "mode", required = false) String mode
```

后端放入模型：

```java
modelAndView.addObject("mode", "reserve");
```

JSP 条件渲染：

```jsp
<c:choose>
    <c:when test="${mode == 'reserve'}">
        <a href="${pageContext.request.contextPath}/reservation/list.html" style="text-decoration:none;color:#666;margin-right:8px;">←</a>
        查找可预约图书
    </c:when>
    <c:otherwise>
        全部图书
    </c:otherwise>
</c:choose>
```

位置：

```text
src/main/webapp/WEB-INF/jsp/reader_books.jsp:200
```

---

## 3. ModelAndView 简介

`ModelAndView` 是 Spring MVC 中用于同时表达「页面数据」和「跳转视图」的对象。

它包含两部分：

```text
Model：页面要使用的数据
View：要渲染或跳转的视图
```

常见写法：

```java
ModelAndView mv = new ModelAndView("页面名");
mv.addObject("key", value);
return mv;
```

含义是：

```text
使用这些数据，渲染这个页面。
```

---

## 4. 在本项目中的 ModelAndView 使用

### 指定页面

```java
ModelAndView modelAndView = new ModelAndView("reader_books");
```

表示渲染名为 `reader_books` 的视图。

在 Spring MVC 配置中，它通常会解析为：

```text
src/main/webapp/WEB-INF/jsp/reader_books.jsp
```

### 传递图书列表

```java
modelAndView.addObject("books", books);
```

JSP 中可以这样使用：

```jsp
<c:forEach items="${books}" var="book">
    ${book.name}
</c:forEach>
```

### 传递模式参数

```java
modelAndView.addObject("mode", "reserve");
```

JSP 中可以这样判断：

```jsp
<c:when test="${mode == 'reserve'}">
    查找可预约图书
</c:when>
```

---

## 5. ModelAndView 常见用法

### 只跳转页面

```java
return new ModelAndView("login");
```

表示跳转到：

```text
login.jsp
```

### 跳转页面并传数据

```java
ModelAndView mv = new ModelAndView("reader_books");
mv.addObject("books", books);
return mv;
```

### 重定向

```java
return new ModelAndView("redirect:/reservation/list.html");
```

表示让浏览器重新请求：

```text
/reservation/list.html
```

---

## 6. 总结

`ModelAndView` 是 Spring MVC 中「页面跳转 + 数据传递」的容器：

```text
ModelAndView("视图名") + addObject("key", value)
```

等价于：

```text
我要渲染哪个页面，以及这个页面需要哪些数据。
```

在本项目中，`mode=reserve` 的传递链路是：

```text
URL 参数
  ↓
Controller 接收
  ↓
ModelAndView.addObject()
  ↓
JSP 通过 ${mode} 判断
  ↓
切换为预约查找上下文
```
