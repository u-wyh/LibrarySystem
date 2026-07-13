#!/usr/bin/env python3
"""
LibrarySystem 图书信息爬虫
===========================
目标：从豆瓣读书爬取图书信息，按分类补充现有图书库的不足。
每个分类目标新增约 5-8 本有详细简介的图书，最终输出 SQL INSERT 语句。

输出文件: output/enriched_books.sql（可直接执行导入）

用法:
    cd scripts/spider
    python3 douban_book_spider.py
"""

import os
import re
import sys
import json
import time
import random
import urllib.parse
from datetime import datetime
from collections import Counter

import requests
from bs4 import BeautifulSoup

# ============================================================
# 配置区
# ============================================================

# 请求头（模拟浏览器）
HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
                  "AppleWebKit/537.36 (KHTML, like Gecko) "
                  "Chrome/120.0.0.0 Safari/537.36",
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "zh-CN,zh;q=0.9,en;q=0.8",
    "Connection": "keep-alive",
}

# 请求超时（秒）
TIMEOUT = 15

# 请求间隔（秒），避免被 ban
MIN_DELAY = 3.5
MAX_DELAY = 6.0

# 输出目录
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_DIR = SCRIPT_DIR

# 已有 ISBN 列表（在 SQL 文件中，执行脚本时自动提取）
SQL_FILE = os.path.join(SCRIPT_DIR, "..", "..", "library_opengauss.sql")

# 分类映射（class_id -> 豆瓣 tag，多个 tag 轮换）
CLASS_TAGS = {
    1:  ["马克思主义", "马列主义"],
    2:  ["哲学", "西方哲学", "中国哲学"],
    3:  ["社会学", "社会科学"],
    4:  ["法律", "政治学", "政治"],
    5:  ["军事", "军事史"],
    6:  ["经济学", "经济"],
    7:  ["文化研究", "文化"],
    8:  ["语言学", "语言"],
    # 9:  文学类已足够 32 本，不补充
    10: ["艺术", "艺术史", "美术"],
    11: ["历史", "中国历史", "世界历史"],
    12: ["科普", "自然科学"],
    13: ["数学", "物理", "化学"],
    14: ["天文学", "地球科学"],
    15: ["生物学", "生物"],
    16: ["医学", "心理学"],
    17: ["农业", "农学"],
    18: ["计算机", "编程", "人工智能", "软件工程"],
    19: ["交通运输"],
    20: ["航空航天"],
    21: ["环境科学", "环保"],
    22: ["百科全书", "通识"],
}

# 分类名称映射
CLASS_NAMES = {
    1: "马克思主义", 2: "哲学", 3: "社会科学总论", 4: "政治法律",
    5: "军事", 6: "经济", 7: "文化", 8: "语言",
    9: "文学", 10: "艺术", 11: "历史地理", 12: "自然科学总论",
    13: "数理科学和化学", 14: "天文学、地球科学", 15: "生物科学",
    16: "医药、卫生", 17: "农业科学", 18: "工业技术",
    19: "交通运输", 20: "航空、航天", 21: "环境科学", 22: "综合",
}

DOUBAN_TAG_URL = "https://book.douban.com/tag/{tag}?start={start}&type=T"


# ============================================================
# 工具函数
# ============================================================

def extract_existing_isbns(sql_path):
    """从 library_opengauss.sql 中提取已有 ISBN，避免重复导入"""
    isbns = set()
    if not os.path.exists(sql_path):
        return isbns
    with open(sql_path, "r", encoding="utf-8") as f:
        content = f.read()
    # 匹配 ISBN 值（在 INSERT 语句的第 4 个值位置）
    # 格式: '9787111126768'
    for m in re.finditer(r"'(\d{13})'", content):
        isbns.add(m.group(1))
    # 也匹配带 X 的 ISBN
    for m in re.finditer(r"'(\d{12}[X\d])'", content):
        isbns.add(m.group(1))
    return isbns


def escape_sql(val):
    """转义 SQL 字符串中的单引号"""
    if val is None:
        return ""
    return val.replace("'", "''")


def assign_location(class_id):
    """根据分类分配馆藏位置"""
    locations = {
        1: "A区-1楼-社科区", 2: "A区-1楼-社科区", 3: "A区-1楼-社科区",
        4: "A区-1楼-社科区", 5: "A区-1楼-社科区", 6: "A区-1楼-社科区",
        7: "A区-2楼-人文区", 8: "A区-2楼-人文区", 9: "A区-2楼-人文区",
        10: "A区-2楼-人文区", 11: "A区-2楼-人文区",
        12: "B区-1楼-科技区", 13: "B区-1楼-科技区", 14: "B区-1楼-科技区",
        15: "B区-1楼-科技区", 16: "B区-1楼-科技区",
        17: "B区-1楼-科技区",
        18: "B区-2楼-工业技术区",
        19: "B区-2楼-工业技术区", 20: "B区-2楼-工业技术区",
        21: "B区-1楼-科技区",
        22: "C区-1楼-综合区",
    }
    return locations.get(class_id, "C区-1楼-综合区")


def assign_shelf(class_id, idx):
    """分配书架编号"""
    prefix_map = {
        1: "MKS", 2: "PHI", 3: "SOC", 4: "LAW", 5: "MIL",
        6: "ECO", 7: "CUL", 8: "LNG", 9: "LIT", 10: "ART",
        11: "HIS", 12: "SCI", 13: "MPS", 14: "AES", 15: "BIO",
        16: "MED", 17: "AGR", 18: "TEC", 19: "TRA", 20: "AER",
        21: "ENV", 22: "GEN",
    }
    prefix = prefix_map.get(class_id, "GEN")
    return f"{prefix}-{idx:04d}"


def normalize_isbn(raw):
    """标准化 ISBN：去空格和横线"""
    if not raw:
        return ""
    return re.sub(r"[\s\-]", "", raw).upper()


def fetch_url(url, retries=3):
    """带重试的 URL 请求"""
    for attempt in range(retries):
        try:
            resp = requests.get(url, headers=HEADERS, timeout=TIMEOUT)
            if resp.status_code == 200:
                return resp.text
            elif resp.status_code == 403:
                print(f"  ⚠ 被屏蔽 (403)，等待更长时间后重试...")
                time.sleep(random.uniform(15, 30))
            else:
                print(f"  ⚠ HTTP {resp.status_code}，重试 {attempt+1}/{retries}")
                time.sleep(random.uniform(5, 10))
        except requests.RequestException as e:
            print(f"  ⚠ 请求异常: {e}，重试 {attempt+1}/{retries}")
            time.sleep(random.uniform(5, 10))
    return None


# ============================================================
# URL 解析（从标签页 HTML 提取图书链接）
# ============================================================

def parse_tag_page(html):
    """
    解析豆瓣标签页，提取图书详情页 URL。
    """
    soup = BeautifulSoup(html, "lxml")
    urls = []

    for item in soup.select("li.subject-item"):
        link = item.select_one("h2 a")
        if link and link.get("href"):
            urls.append(link["href"])

    return urls


# ============================================================
# 详情页解析
# ============================================================

def parse_detail_page(html, class_id, existing_isbns):
    """
    解析豆瓣图书详情页，提取完整图书信息。
    返回 dict 或 None（ISBN 已存在或解析失败）。
    """
    soup = BeautifulSoup(html, "lxml")

    # ---- 书名 ----
    title_tag = soup.select_one("h1 span")
    if not title_tag:
        return None
    name = title_tag.get_text(strip=True)

    # ---- 基本信息区 #info ----
    info_text = ""
    info_div = soup.select_one("#info")
    if info_div:
        info_text = info_div.get_text("\n", strip=True)

    # 作者
    author = ""
    m = re.search(r"作者[：:]\s*(.+?)(?:\n|$)", info_text)
    if m:
        author = m.group(1).split("/")[0].strip()
        author = re.sub(r"\s*\[.*?\]", "", author).strip()

    # 出版社
    publish = ""
    m = re.search(r"出版社[：:]\s*(.+?)(?:\n|$)", info_text)
    if m:
        publish = m.group(1).strip()

    # ISBN
    isbn = ""
    m = re.search(r"ISBN[：:]\s*([\d\-X\s]+?)(?:\n|$)", info_text)
    if m:
        isbn = normalize_isbn(m.group(1))
    if not isbn:
        return None
    if isbn in existing_isbns:
        return None

    # 出版年
    pub_date = "2020-01-01"
    m = re.search(r"(?:出版年|出版日期)[：:]\s*(\d{4})", info_text)
    if m:
        pub_date = f"{m.group(1)}-01-01"

    # 定价
    price = 68.00
    m = re.search(r"定价[：:]\s*([\d.]+)", info_text)
    if m:
        try:
            price = round(float(m.group(1)), 2)
        except ValueError:
            pass

    # 语言（根据书名判断）
    language = "中文"
    if name and re.search(r"[a-zA-Z]{4,}", name):
        eng_ratio = sum(1 for c in name if c.isascii()) / max(len(name), 1)
        if eng_ratio > 0.7:
            language = "English"

    # ---- 内容简介 ----
    introduction = ""

    # 方式1: #link-report 下的 .intro p
    intro_div = soup.select_one("#link-report .intro")
    if intro_div:
        paras = []
        for p in intro_div.select("p"):
            t = p.get_text(strip=True)
            if t:
                paras.append(t)
        introduction = "\n".join(paras)

    # 方式2: 豆瓣新版页面（简介在 div#link-report 的直接文本中，没有 .intro）
    if not introduction or len(introduction) < 20:
        report_div = soup.select_one("#link-report")
        if report_div:
            all_short = report_div.get_text("\n", strip=True)
            # 去除"作者简介"之后的内容
            idx = all_short.find("作者简介")
            if idx > 0:
                all_short = all_short[:idx]
            # 去除"目录"之后的内容
            idx = all_short.find("目录")
            if idx > 0:
                all_short = all_short[:idx]
            # 去除"豆瓣"之后的内容
            idx = all_short.find("豆瓣")
            if idx > 0:
                all_short = all_short[:idx]
            if len(all_short) > len(introduction):
                introduction = all_short.strip()

    # 方式3: 从全文正则提取
    if not introduction or len(introduction) < 20:
        body_text = soup.get_text()
        m = re.search(r"内容简介[：:]\s*(.*?)(?:作者简介|目录|豆瓣)", body_text, re.DOTALL)
        if m:
            intro = m.group(1).strip()[:500]
            # 清理多余空白
            intro = re.sub(r"\s+", " ", intro)
            if len(intro) > len(introduction):
                introduction = intro

    # 最后兜底
    if not introduction:
        introduction = f"《{name}》是{'一部' + language + '著作' if language == '中文' else 'an ' + language + ' work'}，由{author}撰写。"

    introduction = introduction[:500].strip()

    # ---- 组装结果 ----
    book = {
        "name": name[:100],
        "author": author[:100] if author else "佚名",
        "publish": publish[:100] if publish else "人民出版社",
        "isbn": isbn,
        "introduction": introduction,
        "language": language,
        "price": price,
        "pub_date": pub_date,
        "class_id": class_id,
        "number": random.randint(3, 10),
        "location": assign_location(class_id),
    }
    return book


# ============================================================
# 爬取主逻辑
# ============================================================

def crawl_tag(class_id, tag, existing_isbns, target=5):
    """
    按标签爬取图书，返回爬取成功的图书列表。
    """
    books = []
    start = 0
    consecutive_empty = 0
    # 更新现有 ISBN 集合（运行过程中新增的也纳入去重）
    seen_isbns = set(existing_isbns)

    class_name = CLASS_NAMES.get(class_id, "?")
    print(f"\n{'─'*50}")
    print(f"📚 {class_name}  (class_id={class_id}) — 标签: {tag}")
    print(f"{'─'*50}")

    while len(books) < target and start < 60:  # 最多 3 页
        url = DOUBAN_TAG_URL.format(tag=urllib.parse.quote(tag), start=start)
        print(f"  翻页 start={start}", end="", flush=True)

        html = fetch_url(url)
        if not html:
            print("  ✗ 无法访问，跳过此标签")
            break

        book_urls = parse_tag_page(html)
        print(f" → {len(book_urls)} 个结果")

        if not book_urls:
            consecutive_empty += 1
            if consecutive_empty >= 2:
                break
        else:
            consecutive_empty = 0

        for idx, book_url in enumerate(book_urls):
            if len(books) >= target:
                break

            print(f"    [{len(books)+1}/{target}] 详情...", end="", flush=True)

            detail_html = fetch_url(book_url)
            if not detail_html:
                print(" ✗")
                continue

            book = parse_detail_page(detail_html, class_id, seen_isbns)
            if book:
                seen_isbns.add(book["isbn"])
                books.append(book)
                print(f" ✓ {book['name'][:30]}")
            else:
                print(" - 跳过")

            # 请求间隔
            time.sleep(random.uniform(MIN_DELAY, MAX_DELAY))

        start += 20
        time.sleep(random.uniform(2, 4))

    print(f"  → 本分类爬取: {len(books)}/{target} 本")
    return books


# ============================================================
# SQL 输出
# ============================================================

def write_sql_header(f, all_count):
    """写入 SQL 文件头"""
    f.write("-- =========================================\n")
    f.write("-- LibrarySystem 扩充图书数据（爬虫生成）\n")
    f.write(f"-- 生成时间: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
    f.write("-- 来源: 豆瓣读书\n")
    f.write(f"-- 共计: {all_count} 本\n")
    f.write("-- =========================================\n\n")
    f.write("SET client_encoding = 'UTF8';\n\n")


def write_book_sql(f, book, idx):
    """将一本图书写入 SQL INSERT 语句"""
    name = escape_sql(book["name"])
    author = escape_sql(book["author"])
    publish = escape_sql(book["publish"])
    intro = escape_sql(book["introduction"])
    lang = book["language"]
    price = book["price"]
    pub_date = book["pub_date"]
    cid = book["class_id"]
    number = book["number"]
    loc = book["location"]
    shelf = assign_shelf(cid, idx + 200)  # 从 200 开始编号

    f.write(
        f"INSERT INTO book_info(name, author, publish, isbn, introduction, "
        f"language, price, pub_date, class_id, number, status, location, shelf_no, total_stock)\n"
        f"SELECT '{name}', '{author}', '{publish}', '{book['isbn']}', "
        f"'{intro}', '{lang}', {price}, '{pub_date}', {cid}, "
        f"{number}, '在馆', '{loc}', '{shelf}', {number}\n"
        f"WHERE NOT EXISTS (SELECT 1 FROM book_info WHERE isbn = '{book['isbn']}');\n\n"
    )


# ============================================================
# 主流程
# ============================================================

def main():
    print("=" * 60)
    print("📖 LibrarySystem 图书爬虫 v1.0")
    print(f"⏰ {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 60)

    # 0. 加载已有 ISBN
    existing_isbns = extract_existing_isbns(SQL_FILE)
    print(f"\n📋 已从 SQL 文件中提取 {len(existing_isbns)} 个已有 ISBN")

    # 1. 准备输出文件
    output_file = os.path.join(OUTPUT_DIR, "enriched_books.sql")
    all_books = []

    with open(output_file, "w", encoding="utf-8") as f:
        write_sql_header(f, 0)  # 先写头，数量后面更新

        # 2. 定义爬取目标分类
        target_classes = [
            1, 2, 3, 4, 5, 6, 7, 8,
            10, 11, 12, 13, 14, 15, 16, 17,
            19, 20, 21, 22,
        ]
        per_class_target = 5

        # 3. 逐个分类爬取
        for cid in target_classes:
            tags = CLASS_TAGS.get(cid, [])
            crawled = False
            for tag in tags:
                books = crawl_tag(cid, tag, existing_isbns, per_class_target)
                if not books:
                    continue

                for book in books:
                    write_book_sql(f, book, len(all_books))
                    existing_isbns.add(book["isbn"])
                    all_books.append(book)

                if sum(1 for b in all_books if b["class_id"] == cid) >= per_class_target:
                    crawled = True
                    break

            # 如果标签方式不够，换个 tag 再试
            if not crawled:
                remaining = per_class_target - sum(1 for b in all_books if b["class_id"] == cid)
                if remaining > 0 and len(tags) > 1:
                    print(f"\n  → 尝试其他标签补充 {remaining} 本...")
                    for tag in tags[1:]:
                        books = crawl_tag(cid, tag, existing_isbns, remaining)
                        for book in books:
                            write_book_sql(f, book, len(all_books))
                            existing_isbns.add(book["isbn"])
                            all_books.append(book)
                        if sum(1 for b in all_books if b["class_id"] == cid) >= per_class_target:
                            break

            # 分类间间隔
            time.sleep(random.uniform(3, 6))

    # 4. 更新 SQL 文件头中的数量
    with open(output_file, "r", encoding="utf-8") as f:
        content = f.read()
    content = content.replace("-- 共计: 0 本", f"-- 共计: {len(all_books)} 本")
    with open(output_file, "w", encoding="utf-8") as f:
        f.write(content)

    # 5. 统计输出
    print(f"\n\n{'='*60}")
    print(f"📊 爬取完成！")
    print(f"{'='*60}")
    print(f"  总成功爬取: {len(all_books)} 本")
    print(f"  输出文件: {output_file}")

    if all_books:
        class_counter = Counter(b["class_id"] for b in all_books)
        for cid, cnt in sorted(class_counter.items()):
            print(f"    {CLASS_NAMES.get(cid, '?')}: {cnt} 本")

    print(f"\n✅ 请执行: 在数据库中运行 \\i {output_file}")
    print(f"⏰ {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")


if __name__ == "__main__":
    main()
