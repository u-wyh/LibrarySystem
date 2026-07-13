后续加新 SQL 怎么处理只需在 DataInitializer.java 的 sqlFiles 数组里加一行：
~~~
  String[] sqlFiles = {
      "sql/enriched_books.sql",   // 已有的
      "sql/your_new_data.sql",    // 新增的
  };
~~~
以后你爬更多书放到 resources/sql/ 目录下加进来就行，重启应用自动导入。