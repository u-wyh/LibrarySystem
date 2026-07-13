-- =========================================
-- LibrarySystem openGauss 初始化脚本（UTF-8）
-- 执行前请先创建数据库并连接到目标库
-- =========================================

SET client_encoding = 'UTF8';

DROP TABLE IF EXISTS lend_list CASCADE;
DROP TABLE IF EXISTS reader_card CASCADE;
DROP TABLE IF EXISTS reader_info CASCADE;
DROP TABLE IF EXISTS book_info CASCADE;
DROP TABLE IF EXISTS class_info CASCADE;
DROP TABLE IF EXISTS register_qualification CASCADE;
DROP TABLE IF EXISTS admin CASCADE;

CREATE TABLE admin (
    admin_id  BIGINT PRIMARY KEY,
    password  VARCHAR(64) NOT NULL,
    username  VARCHAR(32)
);

INSERT INTO admin (admin_id, password, username) VALUES
(123456, '123456', 'admin');


CREATE TABLE class_info (
    class_id   INTEGER PRIMARY KEY,
    class_name VARCHAR(32) NOT NULL
);

INSERT INTO class_info (class_id, class_name) VALUES
(1, '马克思主义'),
(2, '哲学'),
(3, '社会科学总论'),
(4, '政治法律'),
(5, '军事'),
(6, '经济'),
(7, '文化'),
(8, '语言'),
(9, '文学'),
(10, '艺术'),
(11, '历史地理'),
(12, '自然科学总论'),
(13, '数理科学和化学'),
(14, '天文学、地球科学'),
(15, '生物科学'),
(16, '医药、卫生'),
(17, '农业科学'),
(18, '工业技术'),
(19, '交通运输'),
(20, '航空、航天'),
(21, '环境科学'),
(22, '综合');


CREATE TABLE book_info (
    book_id       BIGSERIAL PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    author        VARCHAR(100) NOT NULL,
    publish       VARCHAR(100) NOT NULL,
    isbn          VARCHAR(32) NOT NULL,
    introduction  TEXT,
    language      VARCHAR(16) NOT NULL,
    price         NUMERIC(10, 2) NOT NULL DEFAULT 0,
    pub_date      DATE NOT NULL,
    class_id      INTEGER,
    number        INTEGER DEFAULT 0
);

INSERT INTO book_info (name, author, publish, isbn, introduction, language, price, pub_date, class_id, number) VALUES
('共产党宣言导读', '王海', '人民出版社', '9787010000001', '马克思主义经典文献导读', '中文', 45.00, '2019-05-01', 1, 8),
('实践论与矛盾论', '李明', '人民出版社', '9787010000002', '马克思主义哲学基础读本', '中文', 39.00, '2018-03-12', 1, 6),
('西方哲学简史', '赵岩', '商务印书馆', '9787010000003', '从古希腊到现代哲学', '中文', 58.00, '2017-09-10', 2, 7),
('逻辑学入门', '陈思', '高等教育出版社', '9787010000004', '形式逻辑与批判性思维', '中文', 42.00, '2020-02-20', 2, 5),
('社会学概论', '孙晨', '北京大学出版社', '9787010000005', '社会结构与社会运行机制', '中文', 63.00, '2021-04-15', 3, 6),
('公共管理学', '周林', '中国人民大学出版社', '9787010000006', '公共事务治理与政策执行', '中文', 66.00, '2022-01-08', 3, 4),
('宪法学原理', '何宇', '法律出版社', '9787010000007', '中国宪法制度基础', '中文', 54.00, '2020-08-01', 4, 9),
('民法总则精讲', '杨帆', '法律出版社', '9787010000008', '民法基础知识与案例', '中文', 69.00, '2021-11-11', 4, 7),
('孙子兵法新解', '刘哲', '军事科学出版社', '9787010000009', '古代兵法与现代战略', '中文', 48.00, '2016-06-06', 5, 5),
('现代战争论', '彭涛', '国防大学出版社', '9787010000010', '信息化战争理论综述', '中文', 72.00, '2019-10-10', 5, 3),
('经济学原理', '曼昆', '机械工业出版社', '9787111126768', '经济学入门经典', '中文', 88.00, '2003-08-05', 6, 10),
('宏观经济学', '高鸿业', '中国人民大学出版社', '9787010000011', '宏观经济运行与政策分析', '中文', 76.00, '2018-12-01', 6, 8),
('中国文化史', '冯文', '中华书局', '9787010000012', '传统文化发展脉络', '中文', 81.00, '2017-05-20', 7, 6),
('传播学概论', '徐宁', '复旦大学出版社', '9787010000013', '大众传播与媒介研究', '中文', 59.00, '2020-07-07', 7, 5),
('现代汉语', '黄伯荣', '高等教育出版社', '9787010000014', '现代汉语语法与修辞', '中文', 52.00, '2015-09-01', 8, 9),
('英语写作教程', 'David Brown', '外语教学与研究出版社', '9787010000015', 'Academic English Writing', 'English', 67.00, '2019-03-03', 8, 6),
('活着', '余华', '作家出版社', '9787506365437', '现实主义文学代表作', '中文', 28.00, '2012-08-01', 9, 8),
('三体', '刘慈欣', '重庆出版社', '9787536692930', '科幻小说', '中文', 49.00, '2008-01-01', 9, 12),
('中国美术史', '郑伟', '中国美术学院出版社', '9787010000016', '中国古今美术发展', '中文', 92.00, '2016-04-04', 10, 4),
('音乐鉴赏', '林清', '上海音乐出版社', '9787010000017', '中外经典音乐导赏', '中文', 46.00, '2021-06-01', 10, 5),
('明朝那些事儿', '当年明月', '中国海关出版社', '9787801656087', '明史通俗读本', '中文', 128.00, '2009-04-06', 11, 6),
('人类简史', '尤瓦尔·赫拉利', '中信出版社', '9787508647357', '人类文明发展简史', '中文', 68.00, '2014-11-01', 11, 6),
('科学方法论', '吴杰', '科学出版社', '9787010000018', '科学研究的一般方法', '中文', 55.00, '2018-01-18', 12, 6),
('自然科学史', '马宁', '科学出版社', '9787010000019', '自然科学发展通史', '中文', 73.00, '2017-02-14', 12, 4),
('高等数学', '同济大学数学系', '高等教育出版社', '9787010000020', '大学理工科基础课程', '中文', 62.00, '2020-09-01', 13, 10),
('大学物理', '张三', '高等教育出版社', '9787010000021', '经典力学与电磁学基础', '中文', 58.00, '2019-09-01', 13, 9),
('地球科学导论', '许峰', '地质出版社', '9787010000022', '地球系统与板块构造', '中文', 64.00, '2018-10-10', 14, 5),
('天文学基础', '郭宁', '北京师范大学出版社', '9787010000023', '宇宙结构与演化', '中文', 61.00, '2021-01-21', 14, 4),
('普通生物学', '王磊', '科学出版社', '9787010000024', '生命科学基础知识', '中文', 57.00, '2019-04-24', 15, 7),
('分子生物学教程', '陈涛', '人民卫生出版社', '9787010000025', '基因表达与调控', '中文', 79.00, '2022-02-02', 15, 5),
('临床医学概论', '赵平', '人民卫生出版社', '9787010000026', '医学临床基础课程', '中文', 85.00, '2020-05-30', 16, 6),
('公共卫生学', '胡静', '人民卫生出版社', '9787010000027', '流行病学与健康管理', '中文', 71.00, '2021-08-08', 16, 5),
('农业生态学', '罗安', '中国农业出版社', '9787010000028', '农业系统与生态环境', '中文', 53.00, '2018-06-16', 17, 6),
('作物栽培学', '周航', '中国农业出版社', '9787010000029', '主要作物栽培技术', '中文', 66.00, '2017-03-19', 17, 5),
('深入理解计算机系统', 'Randal E. Bryant', '机械工业出版社', '9787111544937', '计算机系统经典教材', '中文', 139.00, '2016-11-01', 18, 10),
('Design Patterns', 'Erich Gamma', 'Addison-Wesley', '9780201633610', 'OO design patterns', 'English', 120.00, '1994-01-01', 18, 5),
('Clean Code', 'Robert C. Martin', 'Prentice Hall', '9780132350884', 'Software craftsmanship', 'English', 99.00, '2008-01-01', 18, 7),
('交通工程学', '邓凯', '人民交通出版社', '9787010000030', '道路交通系统分析', '中文', 74.00, '2019-11-11', 19, 5),
('城市轨道交通概论', '郑楠', '中国铁道出版社', '9787010000031', '轨道交通基础与运营', '中文', 69.00, '2020-10-20', 19, 5),
('航空航天概论', '宋宇', '航空工业出版社', '9787010000032', '飞行器与航天工程导论', '中文', 82.00, '2021-12-12', 20, 4),
('航天器设计基础', '梁飞', '国防工业出版社', '9787010000033', '航天器系统工程入门', '中文', 96.00, '2022-06-06', 20, 3),
('环境科学导论', '丁晨', '高等教育出版社', '9787010000034', '环境问题与治理技术', '中文', 58.00, '2019-01-15', 21, 8),
('可持续发展概论', '韩松', '清华大学出版社', '9787010000035', '资源、环境与社会发展', '中文', 63.00, '2020-03-03', 21, 6),
('跨学科研究方法', '唐宁', '北京大学出版社', '9787010000036', '综合类课程研究方法', '中文', 77.00, '2021-09-09', 22, 5),
('大学学习与创新', '顾远', '高等教育出版社', '9787010000037', '综合素养与创新实践', '中文', 49.00, '2023-02-18', 22, 7),
('大雪中的山庄', '东野圭吾', '南海出版公司', '9787020000001', '悬疑推理小说', '中文', 45.00, '2017-01-01', 9, 6),
('三生三世 十里桃花', '唐七', '湖南文艺出版社', '9787020000002', '古风言情长篇小说', '中文', 39.00, '2015-06-01', 9, 8),
('何以笙箫默', '顾漫', '朝华出版社', '9787020000003', '都市言情小说', '中文', 32.00, '2014-08-01', 9, 8),
('11处特工皇妃', '潇湘冬儿', '江苏凤凰文艺出版社', '9787020000004', '穿越题材小说', '中文', 49.00, '2016-10-01', 9, 7),
('明朝那些事儿（1-9）', '当年明月', '中国海关出版社', '9787020000005', '明代历史通俗读本全集', '中文', 299.00, '2013-01-01', 11, 4),
('经济学原理（上下）', '曼昆', '北京大学出版社', '9787020000006', '经济学经典教材套装', '中文', 168.00, '2012-09-01', 6, 6),
('方向', '马克斯·巴里', '译林出版社', '9787020000007', '关于选择与人生方向的小说', '中文', 36.00, '2018-03-01', 22, 5),
('画的秘密', '傅雷', '人民美术出版社', '9787020000008', '艺术欣赏与绘画解读', '中文', 58.00, '2019-04-01', 10, 5),
('造彩虹的人', '毕淑敏', '作家出版社', '9787020000009', '温暖治愈系文学作品', '中文', 35.00, '2020-07-01', 9, 6),
('控方证人', '阿加莎·克里斯蒂', '新星出版社', '9787020000010', '经典法庭推理作品', '中文', 42.00, '2016-09-01', 9, 7),
('少有人走的路', 'M. Scott Peck', '吉林文史出版社', '9787020000011', '心理成长与心智成熟', '中文', 46.00, '2017-05-01', 16, 8),
('追寻生命的意义', '维克多·弗兰克尔', '华夏出版社', '9787020000012', '心理学与意义疗法经典', '中文', 39.00, '2018-11-01', 16, 8),
('秘密花园', '弗朗西丝·霍奇森·伯内特', '人民文学出版社', '9787020000013', '经典儿童文学作品', '中文', 28.00, '2014-03-01', 9, 10),
('解忧杂货店', '东野圭吾', '南海出版公司', '9787020000014', '温情推理小说', '中文', 43.00, '2015-12-01', 9, 10),
('白夜行', '东野圭吾', '南海出版公司', '9787020000015', '长篇社会派推理小说', '中文', 49.00, '2014-09-01', 9, 8),
('嫌疑人X的献身', '东野圭吾', '南海出版公司', '9787020000016', '直木奖获奖推理小说', '中文', 38.00, '2013-08-01', 9, 9),
('许三观卖血记', '余华', '作家出版社', '9787020000017', '现实主义文学作品', '中文', 33.00, '2012-05-01', 9, 8),
('围城', '钱钟书', '人民文学出版社', '9787020000018', '中国现代文学经典', '中文', 36.00, '2011-10-01', 9, 9),
('平凡的世界', '路遥', '北京十月文艺出版社', '9787020000019', '中国当代长篇小说经典', '中文', 98.00, '2013-03-01', 9, 8),
('百年孤独', '加西亚·马尔克斯', '南海出版公司', '9787020000020', '魔幻现实主义代表作', '中文', 55.00, '2011-06-01', 9, 8),
('Java编程思想', 'Bruce Eckel', '机械工业出版社', '9787020000021', 'Java 语言经典著作', '中文', 128.00, '2018-01-01', 18, 6),
('操作系统导论', 'Arpaci-Dusseau', '机械工业出版社', '9787020000022', 'Operating Systems: Three Easy Pieces', '中文', 89.00, '2020-02-01', 18, 7),
('算法导论', 'Thomas H. Cormen', '机械工业出版社', '9787020000023', '计算机算法领域经典教材', '中文', 118.00, '2013-09-01', 13, 7),
('计算机网络', '谢希仁', '电子工业出版社', '9787020000024', '计算机网络体系结构与协议', '中文', 69.00, '2021-01-01', 18, 10),
('深度学习', 'Ian Goodfellow', '人民邮电出版社', '9787020000025', '深度学习基础与实践', '中文', 129.00, '2018-08-01', 18, 6),
('时间简史', '史蒂芬·霍金', '湖南科学技术出版社', '9787020000026', '宇宙学科普经典', '中文', 45.00, '2010-04-01', 14, 9),
('万历十五年', '黄仁宇', '中华书局', '9787020000027', '明代历史研究经典', '中文', 39.00, '2011-07-01', 11, 8),
('人间失格', '太宰治', '江苏凤凰文艺出版社', '9787020000028', '日本文学经典', '中文', 32.00, '2016-02-01', 9, 8),
('局外人', '阿尔贝·加缪', '上海译文出版社', '9787020000029', '存在主义文学代表作', '中文', 30.00, '2015-03-01', 9, 8),
('动物农场', '乔治·奥威尔', '上海译文出版社', '9787020000030', '政治寓言小说', '中文', 35.00, '2014-06-01', 9, 8),
('1984', '乔治·奥威尔', '上海译文出版社', '9787020000031', '反乌托邦文学经典', '中文', 39.00, '2014-06-01', 9, 8),
('小王子', '圣埃克苏佩里', '人民文学出版社', '9787020000032', '世界经典童话', '中文', 26.00, '2012-04-01', 9, 12),
('红楼梦', '曹雪芹', '人民文学出版社', '9787020000033', '中国古典四大名著之一', '中文', 88.00, '2010-01-01', 9, 8),
('西游记', '吴承恩', '人民文学出版社', '9787020000034', '中国古典四大名著之一', '中文', 82.00, '2010-01-01', 9, 8),
('三国演义', '罗贯中', '人民文学出版社', '9787020000035', '中国古典四大名著之一', '中文', 86.00, '2010-01-01', 9, 8),
('水浒传', '施耐庵', '人民文学出版社', '9787020000036', '中国古典四大名著之一', '中文', 84.00, '2010-01-01', 9, 8),
('百年孤独2', '加西亚·马尔克斯', '南海出版公司', '9787020000037', '百年孤独系列读者扩展版本', '中文', 58.00, '2013-05-01', 9, 5),
('追风筝的人', '卡勒德·胡赛尼', '上海人民出版社', '9787020000038', '阿富汗题材文学经典', '中文', 39.00, '2012-11-01', 9, 9),
('灿烂千阳', '卡勒德·胡赛尼', '上海人民出版社', '9787020000039', '女性命运题材长篇小说', '中文', 42.00, '2013-02-01', 9, 9),
('不能承受的生命之轻', '米兰·昆德拉', '上海译文出版社', '9787020000040', '哲思小说经典', '中文', 45.00, '2011-09-01', 9, 8),
('挪威的森林', '村上春树', '上海译文出版社', '9787020000041', '日本现代文学代表作', '中文', 38.00, '2012-07-01', 9, 9),
('海边的卡夫卡', '村上春树', '上海译文出版社', '9787020000042', '长篇小说代表作', '中文', 49.00, '2013-04-01', 9, 8),
('Kafka on the Shore', 'Haruki Murakami', 'Vintage', '9787020000043', 'English edition of Kafka on the Shore', 'English', 79.00, '2005-01-01', 9, 6),
('Refactoring', 'Martin Fowler', 'Addison-Wesley', '9787020000044', 'Improving the Design of Existing Code', 'English', 139.00, '2018-11-20', 18, 6),
('Code Complete', 'Steve McConnell', 'Microsoft Press', '9787020000045', 'A Practical Handbook of Software Construction', 'English', 129.00, '2004-06-09', 18, 6),
('The Pragmatic Programmer', 'Andrew Hunt', 'Addison-Wesley', '9787020000046', 'Classic book for software developers', 'English', 118.00, '2019-09-13', 18, 7),
('Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', '9787020000047', 'Algorithm design and analysis classic', 'English', 149.00, '2009-07-31', 13, 6),
('Artificial Intelligence: A Modern Approach', 'Stuart Russell', 'Pearson', '9787020000048', 'Comprehensive AI textbook', 'English', 159.00, '2021-04-20', 18, 5),
('Deep Learning with Python', 'Francois Chollet', 'Manning', '9787020000049', 'Practical deep learning with Keras', 'English', 119.00, '2021-12-07', 18, 6),
('Python Crash Course', 'Eric Matthes', 'No Starch Press', '9787020000050', 'A Hands-On, Project-Based Introduction to Programming', 'English', 98.00, '2019-05-03', 18, 8);


CREATE TABLE reader_info (
    reader_id    BIGSERIAL PRIMARY KEY,
    name         VARCHAR(32) NOT NULL,
    sex          VARCHAR(8) NOT NULL,
    reader_type  VARCHAR(10) NOT NULL DEFAULT '学生',
    birth        DATE NOT NULL,
    address      VARCHAR(128) NOT NULL,
    reader_no    VARCHAR(16) NOT NULL
);

ALTER SEQUENCE reader_info_reader_id_seq RESTART WITH 10000;

INSERT INTO reader_info (name, sex, reader_type, birth, address, reader_no) VALUES
('张华', '男', '学生', '2002-06-10', '天津市', '00010000'),
('王小伟', '男', '学生', '2001-02-01', '北京市', '00010001'),
('王莉莉', '女', '学生', '2002-04-15', '浙江省杭州市', '00010002'),
('张明月', '男', '学生', '2001-08-29', '陕西省西安市', '00010003'),
('李一龙', '男', '老师', '1990-01-01', '陕西省西安市', '10010004'),
('李二凤', '男', '老师', '1988-05-03', '山东省青岛市', '10010005');


CREATE TABLE reader_card (
    reader_id BIGINT PRIMARY KEY,
    username  VARCHAR(32) NOT NULL,
    password  VARCHAR(64) NOT NULL
);

INSERT INTO reader_card (reader_id, username, password) VALUES
(10000, '张华', '123456'),
(10001, '王小伟', '123456'),
(10002, '王莉莉', '123456'),
(10003, '张明月', '123456'),
(10004, '李一龙', '123456'),
(10005, '李二凤', '123456');

CREATE TABLE lend_list (
    ser_num    BIGSERIAL PRIMARY KEY,
    book_id    BIGINT NOT NULL,
    reader_id  BIGINT NOT NULL,
    lend_date  TIMESTAMP,
    back_date  TIMESTAMP
);

INSERT INTO lend_list (book_id, reader_id, lend_date, back_date) VALUES
(1, 10000, '2026-04-01 09:00:00', NULL),
(2, 10001, '2026-03-20 14:00:00', '2026-04-05 10:00:00'),
(4, 10004, '2026-04-02 11:30:00', NULL);

CREATE TABLE register_qualification (
    id           BIGSERIAL PRIMARY KEY,
    name         VARCHAR(32) NOT NULL,
    reader_no    VARCHAR(16) NOT NULL,
    reader_type  VARCHAR(10) NOT NULL DEFAULT '学生',
    status       INTEGER DEFAULT 0
);

INSERT INTO register_qualification (name, reader_no, reader_type, status) VALUES
('赵强', '00020001', '学生', 0),
('钱老师', '10030001', '老师', 0),
('孙同学', '00020002', '学生', 1);


-- =========================================
-- 2026-07-13 人员B：图书互动模块
-- =========================================
CREATE TABLE IF NOT EXISTS favorite (
    favorite_id BIGSERIAL PRIMARY KEY,
    reader_id   BIGINT NOT NULL,
    book_id     BIGINT NOT NULL,
    create_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT fk_favorite_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_favorite_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT uq_favorite_reader_book UNIQUE (reader_id, book_id)
);

CREATE TABLE IF NOT EXISTS review (
    review_id   BIGSERIAL PRIMARY KEY,
    reader_id   BIGINT NOT NULL,
    book_id     BIGINT NOT NULL,
    content     VARCHAR(1000) NOT NULL,
    review_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    status      INTEGER NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    CONSTRAINT fk_review_reader_v2 FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_review_book_v2 FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT uq_review_reader_book_v2 UNIQUE (reader_id, book_id)
);

CREATE TABLE IF NOT EXISTS rating (
    rating_id BIGSERIAL PRIMARY KEY,
    reader_id BIGINT NOT NULL,
    book_id   BIGINT NOT NULL,
    score     INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),
    rate_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT fk_rating_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_rating_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE CASCADE,
    CONSTRAINT uq_rating_reader_book UNIQUE (reader_id, book_id)
);

CREATE TABLE IF NOT EXISTS user_behavior (
    behavior_id   BIGSERIAL PRIMARY KEY,
    reader_id     BIGINT NOT NULL,
    book_id       BIGINT,
    behavior_type VARCHAR(32) NOT NULL,
    keyword       VARCHAR(256),
    behavior_time TIMESTAMP NOT NULL DEFAULT current_timestamp,
    CONSTRAINT fk_behavior_reader FOREIGN KEY (reader_id) REFERENCES reader_info(reader_id) ON DELETE CASCADE,
    CONSTRAINT fk_behavior_book FOREIGN KEY (book_id) REFERENCES book_info(book_id) ON DELETE SET NULL,
    CONSTRAINT ck_behavior_type CHECK (behavior_type IN ('SEARCH', 'BORROW', 'FAVORITE', 'UNFAVORITE', 'RATING', 'REVIEW', 'VIEW'))
);

COMMENT ON TABLE favorite IS '人员B：读者图书收藏表';
COMMENT ON TABLE review IS '人员B：读者图书评论表';
COMMENT ON TABLE rating IS '人员B：读者图书评分表';
COMMENT ON TABLE user_behavior IS '人员B：读者图书业务行为记录表';

CREATE INDEX IF NOT EXISTS idx_favorite_book ON favorite(book_id);
CREATE INDEX IF NOT EXISTS idx_review_book_time ON review(book_id, review_time DESC);
CREATE INDEX IF NOT EXISTS idx_rating_book ON rating(book_id);
CREATE INDEX IF NOT EXISTS idx_behavior_reader_time ON user_behavior(reader_id, behavior_time DESC);
CREATE INDEX IF NOT EXISTS idx_behavior_type_time ON user_behavior(behavior_type, behavior_time DESC);

-- 图书互动默认演示数据
INSERT INTO favorite(reader_id, book_id)
SELECT 10000, 1 WHERE NOT EXISTS (SELECT 1 FROM favorite WHERE reader_id = 10000 AND book_id = 1);
INSERT INTO rating(reader_id, book_id, score)
SELECT 10000, 1, 5 WHERE NOT EXISTS (SELECT 1 FROM rating WHERE reader_id = 10000 AND book_id = 1);
INSERT INTO review(reader_id, book_id, content)
SELECT 10000, 1, '内容清晰，适合作为入门读物。'
WHERE NOT EXISTS (SELECT 1 FROM review WHERE reader_id = 10000 AND book_id = 1);
INSERT INTO user_behavior(reader_id, book_id, behavior_type, keyword)
SELECT 10000, 1, 'FAVORITE', NULL
WHERE NOT EXISTS (
    SELECT 1 FROM user_behavior WHERE reader_id = 10000 AND book_id = 1 AND behavior_type = 'FAVORITE'
);
