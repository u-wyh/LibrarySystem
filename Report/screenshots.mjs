import { chromium } from 'playwright';
import fs from 'fs';
import path from 'path';

const PROXY = 'http://172.27.224.1:7899';
const BASE_URL = 'http://188.166.186.248:8081';
const FIGURES_DIR = '/home/niedongliang/workspace/LibrarySystem/Report/figures';

// Ensure figures directory exists
fs.mkdirSync(FIGURES_DIR, { recursive: true });

async function lazymin(ms) {
  await new Promise(r => setTimeout(r, ms || 1000));
}

async function takeScreenshot(page, name, opts = {}) {
  const filepath = path.join(FIGURES_DIR, name);
  const fullPage = opts.fullPage !== undefined ? opts.fullPage : true;
  await page.screenshot({ path: filepath, fullPage });
  console.log(`  ✓ Screenshot saved: ${name}`);
  return filepath;
}

async function main() {
  console.log('Launching browser with proxy...');
  const browser = await chromium.launch({
    headless: true,
    proxy: { server: PROXY },
    args: ['--no-sandbox', '--disable-setuid-sandbox']
  });

  const context = await browser.newContext({
    viewport: { width: 1280, height: 800 },
    ignoreHTTPSErrors: true
  });

  const page = await context.newPage();

  console.log('\n' + '='.repeat(60));
  console.log('1. LOGIN PAGE');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/login.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1000);
  await takeScreenshot(page, 'index.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('2. READER LOGIN');
  console.log('='.repeat(60));

  // Login as reader: 10000 / 123456
  // Fill username
  const usernameInput = page.locator('input[name="username"]');
  await usernameInput.fill('10000');
  await lazymin(500);
  // Fill password
  const passwordInput = page.locator('input[name="password"]');
  await passwordInput.fill('123456');
  await lazymin(500);
  // Click login button - select reader role (radio button)
  const readerRadio = page.locator('input[type="radio"][value*="reader"]');
  if (await readerRadio.count() > 0) {
    await readerRadio.check();
    await lazymin(300);
  }
  const loginBtn = page.locator('button[type="submit"], input[type="submit"], button:has-text("登录"), button:has-text("Login")');
  await loginBtn.click();
  await lazymin(2000);

  // ======== READER SIDE SCREENSHOTS ========

  console.log('\n' + '='.repeat(60));
  console.log('3. READER - Search / Browse Books');
  console.log('='.repeat(60));

  // Navigate to book search
  await page.goto(`${BASE_URL}/reader/books.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_search_book.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('4. READER - Multi-keyword search');
  console.log('='.repeat(60));

  // Try to do a multi-keyword search
  const searchInput = page.locator('input[type="text"], input[name*="search"], input[name*="keyword"], input[name*="query"]').first();
  if (await searchInput.count() > 0) {
    await searchInput.fill('计算机');
    await lazymin(300);
    const searchBtn = page.locator('button:has-text("搜索"), button:has-text("查询"), button:has-text("Search")').first();
    if (await searchBtn.count() > 0) {
      await searchBtn.click();
      await lazymin(2000);
    }
  }
  await takeScreenshot(page, 'multi-keywords_search.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('5. READER - Lend a book successfully');
  console.log('='.repeat(60));

  // Navigate to a book detail page to lend
  // First find a book with available stock
  await page.goto(`${BASE_URL}/reader/books.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1000);

  // Try clicking first "借阅" or "借书" or detail button
  const borrowBtn = page.locator('a:has-text("借阅"), a:has-text("借书"), button:has-text("借阅"), a:has-text("详情")').first();
  if (await borrowBtn.count() > 0) {
    await borrowBtn.click();
    await lazymin(2000);
  }
  await takeScreenshot(page, 'reader_lend_book_successfully.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('6. READER - Modify personal info');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/info.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_modify_personal_information.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('7. READER - Modify password');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/password.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_modify_passwords.png', { fullPage: false });

  // ======== NEW SEMESTER FEATURES - READER SIDE ========

  console.log('\n' + '='.repeat(60));
  console.log('8. READER - Reservation (预约)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/reservation.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_reservation.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('9. READER - Credit score (信用分)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/credit.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_credit.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('10. READER - Credit history');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/credit/history.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_credit_history.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('11. READER - Annual report (年度阅读报告)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/annual/report.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_annual_report.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('12. READER - Messages (消息中心)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/messages.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_messages.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('13. READER - Main page with new nav');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/reader/main.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'reader_main_new_nav.png', { fullPage: false });

  // ======== LOGOUT AND LOGIN AS ADMIN ========

  console.log('\n' + '='.repeat(60));
  console.log('14. ADMIN LOGIN');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/login.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1000);
  await takeScreenshot(page, 'login_page.png', { fullPage: false });

  // Login as admin: 123456 / 123456
  const adminUsername = page.locator('input[name="username"]');
  await adminUsername.fill('123456');
  await lazymin(500);
  const adminPassword = page.locator('input[name="password"]');
  await adminPassword.fill('123456');
  await lazymin(500);
  // Select admin role
  const adminRadio = page.locator('input[type="radio"][value*="admin"], input[type="radio"][value*="Admin"]');
  if (await adminRadio.count() > 0) {
    await adminRadio.check();
    await lazymin(300);
  }
  const adminLoginBtn = page.locator('button[type="submit"], input[type="submit"], button:has-text("登录"), button:has-text("Login")');
  await adminLoginBtn.click();
  await lazymin(2000);

  // ======== ADMIN SIDE SCREENSHOTS ========

  console.log('\n' + '='.repeat(60));
  console.log('15. ADMIN - Main page');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/main.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_main.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('16. ADMIN - Books list');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/books.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_books_show.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('17. ADMIN - Batch add books');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/books/add/batch.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_batch_add_book.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('18. ADMIN - Manager add single book');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/books/add.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'manager_add_book.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('19. ADMIN - Lend records');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/lend/list.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_lend.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('20. ADMIN - Export lend records');
  console.log('='.repeat(60));

  await takeScreenshot(page, 'admin_export_lend.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('21. ADMIN - Old register white list');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/register/list.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_register.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('22. ADMIN - Add register white list');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/register/add.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_add_regis.png', { fullPage: false });

  // ======== NEW SEMESTER ADMIN FEATURES ========

  console.log('\n' + '='.repeat(60));
  console.log('23. ADMIN - Credit list (信用分管理)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/credit/list.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_credit_list.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('24. ADMIN - Role management (角色管理)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/role/list.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_role_mgmt.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('25. ADMIN - Librarian management (馆员管理)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/librarian/list.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_librarian_mgmt.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('26. ADMIN - System log (系统日志)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/log/list.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_system_log.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('27. ADMIN - Data backup (数据备份)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/backup/list.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_data_backup.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('28. ADMIN - Director dashboard (资产看板)');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/dashboard.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'director_dashboard.png', { fullPage: false });

  console.log('\n' + '='.repeat(60));
  console.log('29. ADMIN - Main page with new menu');
  console.log('='.repeat(60));

  await page.goto(`${BASE_URL}/admin/main.html`, { waitUntil: 'networkidle', timeout: 60000 });
  await lazymin(1500);
  await takeScreenshot(page, 'admin_main_new_menu.png', { fullPage: false });

  // Close browser
  await browser.close();

  console.log('\n' + '='.repeat(60));
  console.log('ALL SCREENSHOTS COMPLETED');
  console.log('='.repeat(60));

  // List all files
  const files = fs.readdirSync(FIGURES_DIR).filter(f => f.endsWith('.png'));
  console.log(`Total screenshots: ${files.length}`);
  files.forEach(f => console.log(`  - ${f}`));
}

main().catch(err => {
  console.error('Error:', err);
  process.exit(1);
});
