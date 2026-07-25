const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');

const baseUrl = process.env.REPORT_BASE_URL || 'http://127.0.0.1:8081';
const figuresDir = path.join(__dirname, 'figures');
fs.mkdirSync(figuresDir, { recursive: true });

const readerPages = [
  ['reader_home_current.png', '/reader_main.html'],
  ['reader_books_current.png', '/reader_books.html'],
  ['reader_favorites_current.png', '/favorites.html'],
  ['reader_rank_current.png', '/rank'],
  ['reader_lends_current.png', '/mylend.html'],
  ['reader_reservations_current.png', '/reservation/list.html'],
  ['reader_purchase_current.png', '/reader_purchase.html'],
  ['reader_credit_current.png', '/reader_credit.html'],
  ['reader_annual_report_current.png', '/reader_annual_report.html'],
  ['reader_announcements_current.png', '/reader_announcements.html'],
  ['reader_profile_current.png', '/reader_info.html'],
  ['reader_ai_current.png', '/chat.html'],
  ['reader_messages_current.png', '/reader_messages.html']
];

const adminPages = [
  ['admin_home_current.png', '/admin_main.html'],
  ['admin_books_current.png', '/admin_books.html'],
  ['admin_readers_current.png', '/allreaders.html'],
  ['admin_lends_current.png', '/lendlist.html'],
  ['admin_reviews_current.png', '/admin_reviews.html'],
  ['admin_rank_current.png', '/admin_rank.html'],
  ['admin_behavior_current.png', '/behavior'],
  ['admin_profiles_current.png', '/admin_profiles.html'],
  ['admin_suggestions_current.png', '/admin_suggestions.html'],
  ['admin_roles_current.png', '/admin_role_mgmt.html'],
  ['admin_librarians_current.png', '/admin_librarian_mgmt.html'],
  ['admin_announcements_current.png', '/admin_announcements.html'],
  ['admin_notifications_current.png', '/admin_notifications.html'],
  ['admin_borrow_rules_current.png', '/admin_borrow_rules.html'],
  ['admin_credit_current.png', '/admin_credit_list.html'],
  ['admin_logs_current.png', '/admin_system_log.html'],
  ['admin_backup_current.png', '/admin_data_backup.html'],
  ['admin_dashboard_current.png', '/director_dashboard.html'],
  ['admin_statistics_redis_current.png', '/admin_statistics.html']
];

const librarianPages = [
  ['librarian_home_current.png', '/lib/main.html'],
  ['librarian_reservations_current.png', '/lib/reservations.html'],
  ['librarian_overdue_current.png', '/lib/overdue_list.html'],
  ['librarian_inventory_current.png', '/lib/inventory.html'],
  ['librarian_suggestions_current.png', '/lib/suggestions.html'],
  ['librarian_credit_current.png', '/lib/credit_list.html']
];

async function login(page, account) {
  await page.goto(`${baseUrl}/login.html`, { waitUntil: 'networkidle' });
  const result = await page.evaluate(async ({ account }) => {
    const body = new URLSearchParams({ id: account, passwd: '123456' });
    const response = await fetch('/api/loginCheck', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: body.toString()
    });
    return response.json();
  }, { account });
  if (!['1', '2', '3'].includes(String(result.stateCode).trim())) {
    throw new Error(`login failed for ${account}: ${JSON.stringify(result)}`);
  }
  console.log(`LOGIN ${account} state=${result.stateCode}`);
}

async function capturePages(page, items) {
  for (const [filename, route] of items) {
    try {
      await page.goto(`${baseUrl}${route}`, {
        waitUntil: 'networkidle',
        timeout: 30000
      });
      await page.waitForTimeout(600);
      await page.screenshot({
        path: path.join(figuresDir, filename),
        fullPage: false
      });
      console.log(`OK ${filename} ${page.url()}`);
    } catch (error) {
      console.error(`FAIL ${filename}: ${error.message}`);
    }
  }
}

(async () => {
  const browser = await chromium.launch({ headless: true });
  const context = await browser.newContext({
    viewport: { width: 1440, height: 900 },
    ignoreHTTPSErrors: true
  });
  const page = await context.newPage();

  await page.goto(`${baseUrl}/login.html`, { waitUntil: 'networkidle' });
  await page.screenshot({
    path: path.join(figuresDir, 'login_current.png'),
    fullPage: false
  });

  await login(page, '10000');
  await capturePages(page, readerPages);

  await context.clearCookies();
  await login(page, '123456');
  await capturePages(page, adminPages);

  await context.clearCookies();
  await login(page, '20000001');
  await capturePages(page, librarianPages);

  await browser.close();
})().catch(error => {
  console.error(error);
  process.exit(1);
});
