-- =========================================
-- 演示数据增强脚本
-- 目标：补充更丰富的图书、读者、老师、馆员账号，方便汇报和测试。
-- 所有演示账号密码统一为 123456。
-- =========================================

SET client_encoding = 'UTF8';

-- =========================================
-- 1. 馆员账号：使用 /lib/login.html 登录
-- =========================================
UPDATE librarian
SET password = md5('123456'), role_id = 2, status = 1
WHERE employee_no = '20000001';

INSERT INTO librarian(name, employee_no, password, role_id, phone, email, status)
SELECT '借阅服务馆员', '20000002', md5('123456'), 2, '13800000002', 'circulation@library.com', 1
WHERE NOT EXISTS (SELECT 1 FROM librarian WHERE employee_no = '20000002');

INSERT INTO librarian(name, employee_no, password, role_id, phone, email, status)
SELECT '采编馆员', '20000003', md5('123456'), 2, '13800000003', 'catalog@library.com', 1
WHERE NOT EXISTS (SELECT 1 FROM librarian WHERE employee_no = '20000003');

INSERT INTO librarian(name, employee_no, password, role_id, phone, email, status)
SELECT '典藏馆员', '20000004', md5('123456'), 2, '13800000004', 'collection@library.com', 1
WHERE NOT EXISTS (SELECT 1 FROM librarian WHERE employee_no = '20000004');

SELECT setval('librarian_lib_id_seq', (SELECT GREATEST(COALESCE(MAX(lib_id), 1), 1) FROM librarian));

-- =========================================
-- 2. 读者/教师账号：使用 /login.html 登录
-- =========================================
INSERT INTO reader_info(reader_id, name, sex, reader_type, birth, address, reader_no, role_id)
SELECT 10010, '陈子昂', '男', '学生', '2003-03-12', '上海市宝山区', 'S20260010', 4
WHERE NOT EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10010);
INSERT INTO reader_card(reader_id, username, password)
SELECT 10010, '陈子昂', '123456'
WHERE NOT EXISTS (SELECT 1 FROM reader_card WHERE reader_id = 10010);

INSERT INTO reader_info(reader_id, name, sex, reader_type, birth, address, reader_no, role_id)
SELECT 10011, '林雨桐', '女', '学生', '2004-07-21', '江苏省南京市', 'S20260011', 4
WHERE NOT EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10011);
INSERT INTO reader_card(reader_id, username, password)
SELECT 10011, '林雨桐', '123456'
WHERE NOT EXISTS (SELECT 1 FROM reader_card WHERE reader_id = 10011);

INSERT INTO reader_info(reader_id, name, sex, reader_type, birth, address, reader_no, role_id)
SELECT 10012, '周明轩', '男', '学生', '2002-11-08', '浙江省杭州市', 'S20260012', 4
WHERE NOT EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10012);
INSERT INTO reader_card(reader_id, username, password)
SELECT 10012, '周明轩', '123456'
WHERE NOT EXISTS (SELECT 1 FROM reader_card WHERE reader_id = 10012);

INSERT INTO reader_info(reader_id, name, sex, reader_type, birth, address, reader_no, role_id)
SELECT 10013, '许清欢', '女', '学生', '2003-09-30', '安徽省合肥市', 'S20260013', 4
WHERE NOT EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10013);
INSERT INTO reader_card(reader_id, username, password)
SELECT 10013, '许清欢', '123456'
WHERE NOT EXISTS (SELECT 1 FROM reader_card WHERE reader_id = 10013);

INSERT INTO reader_info(reader_id, name, sex, reader_type, birth, address, reader_no, role_id)
SELECT 10030, '赵教授', '男', '老师', '1981-04-16', '上海市杨浦区', 'T20260030', 3
WHERE NOT EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10030);
INSERT INTO reader_card(reader_id, username, password)
SELECT 10030, '赵教授', '123456'
WHERE NOT EXISTS (SELECT 1 FROM reader_card WHERE reader_id = 10030);

INSERT INTO reader_info(reader_id, name, sex, reader_type, birth, address, reader_no, role_id)
SELECT 10031, '钱老师', '女', '老师', '1986-10-05', '上海市静安区', 'T20260031', 3
WHERE NOT EXISTS (SELECT 1 FROM reader_info WHERE reader_id = 10031);
INSERT INTO reader_card(reader_id, username, password)
SELECT 10031, '钱老师', '123456'
WHERE NOT EXISTS (SELECT 1 FROM reader_card WHERE reader_id = 10031);

UPDATE reader_info SET role_id = 3 WHERE reader_type = '老师';
UPDATE reader_info SET role_id = 4 WHERE reader_type = '学生';
SELECT setval('reader_info_reader_id_seq', (SELECT GREATEST(COALESCE(MAX(reader_id), 10000), 10000) FROM reader_info));

-- =========================================
-- 3. 补充适合功能演示的图书
-- =========================================
INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT '操作系统概念', 'Abraham Silberschatz', '机械工业出版社', '9787111604365', '操作系统课程经典教材，覆盖进程、线程、内存管理、文件系统和虚拟化。', '中文', 119.00, '2021-08-01', 18, 8, '在馆', 'B区-2楼-工业技术区', 'OS-001', 8
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787111604365');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT '现代操作系统', 'Andrew S. Tanenbaum', '机械工业出版社', '9787111573692', '系统讲解操作系统设计思想，适合操作系统课程和考研复习。', '中文', 128.00, '2020-06-01', 18, 7, '在馆', 'B区-2楼-工业技术区', 'OS-002', 7
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787111573692');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT '数据库系统概念', 'Abraham Silberschatz', '机械工业出版社', '9787111375296', '数据库理论经典教材，包含关系模型、SQL、事务、恢复和数据库设计。', '中文', 99.00, '2019-09-01', 18, 9, '在馆', 'B区-2楼-工业技术区', 'DB-001', 9
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787111375296');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT 'MySQL 必知必会', 'Ben Forta', '人民邮电出版社', '9787115191120', '面向初学者的 SQL 和 MySQL 入门读物，适合做数据库项目实践。', '中文', 49.00, '2018-05-01', 18, 10, '在馆', 'B区-2楼-工业技术区', 'DB-002', 10
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787115191120');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT 'Spring 实战', 'Craig Walls', '人民邮电出版社', '9787115417305', 'Spring 框架开发经典书，适合 Java Web 和后端项目学习。', '中文', 99.00, '2020-10-01', 18, 6, '在馆', 'B区-2楼-工业技术区', 'WEB-001', 6
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787115417305');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT 'Vue.js 设计与实现', '霍春阳', '人民邮电出版社', '9787115583864', '讲解 Vue 响应式、组件和渲染机制，适合前端进阶。', '中文', 109.00, '2022-01-01', 18, 5, '在馆', 'B区-2楼-工业技术区', 'WEB-002', 5
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787115583864');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT '机器学习', '周志华', '清华大学出版社', '9787302423287', '机器学习中文经典教材，覆盖监督学习、无监督学习和模型评估。', '中文', 88.00, '2016-01-01', 18, 8, '在馆', 'B区-2楼-工业技术区', 'AI-001', 8
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787302423287');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT '人工智能：一种现代的方法', 'Stuart Russell', '人民邮电出版社', '9787115598110', '人工智能领域综合教材，适合搜索、推荐、智能问答等功能背景学习。', '中文', 159.00, '2022-09-01', 18, 6, '在馆', 'B区-2楼-工业技术区', 'AI-002', 6
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787115598110');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT '数据结构与算法分析', 'Mark Allen Weiss', '机械工业出版社', '9787111528396', '数据结构与算法分析经典教材，覆盖表、树、图、排序和复杂度分析。', '中文', 89.00, '2018-03-01', 13, 7, '在馆', 'B区-1楼-科技区', 'ALG-001', 7
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787111528396');

INSERT INTO book_info(name, author, publish, isbn, introduction, language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)
SELECT '软件工程：实践者的研究方法', 'Roger S. Pressman', '机械工业出版社', '9787111636908', '软件工程经典教材，适合项目需求分析、设计、测试和维护学习。', '中文', 118.00, '2021-03-01', 18, 6, '在馆', 'B区-2楼-工业技术区', 'SE-001', 6
WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '9787111636908');

SELECT setval('book_info_book_id_seq', (SELECT GREATEST(COALESCE(MAX(book_id), 1), 1) FROM book_info));
