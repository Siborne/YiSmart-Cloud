const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const base = (process.env.YISMART_BASE || 'http://127.0.0.1').replace(/\/$/, '');
const token = process.env.YISMART_TOKEN || '';
const outDir = path.resolve(process.cwd(), 'assets/readme/screenshots');

const screenshots = [
  ['dashboard', '/index', 'dashboard'],
  ['project', '/serve/project', 'table-page2'],
  ['plan', '/serve/plan', 'table'],
  ['level', '/serve/level', 'table'],
  ['elder-info', '/serve/oldPeople', 'table'],
  ['room', '/liveIn/room', 'table'],
  ['floor', '/liveIn/floor', 'table'],
  ['bed', '/liveIn/bedPreview', 'bed'],
  ['checkin', '/enterQuit/checkIn', 'table'],
  ['checkin-config', '/tool/checkInConfig', 'table'],
  ['contract', '/tool/contract', 'table'],
  ['bill', '/tool/detail', 'table'],
  ['visit', '/ppointment/reservation', 'table'],
  ['assessment', '/enterQuit/assessment', 'table'],
  ['assessment-detail', '/serve/assessment-view/index/920001', 'detail'],
  ['user', '/system/user', 'table'],
  ['role', '/system/role', 'table'],
  ['menu', '/system/menu', 'table'],
  ['notice', '/system/notice', 'table'],
  ['job', '/monitor/job', 'table'],
];

async function waitForPageReady(page, kind) {
  await page.waitForTimeout(2500);
  if (kind === 'table') {
    await page.locator('.el-table__row').first().waitFor({ state: 'visible', timeout: 15000 }).catch(() => {});
  } else if (kind === 'table-page2') {
    await page.locator('.el-table__row').first().waitFor({ state: 'visible', timeout: 15000 }).catch(() => {});
    await page.locator('.el-pager li.number', { hasText: '2' }).click({ timeout: 5000 }).catch(() => {});
    await page.waitForTimeout(1500);
  } else if (kind === 'bed') {
    await page.getByText('全部床位', { exact: true }).click({ timeout: 5000 }).catch(() => {});
    await page.waitForTimeout(1200);
    await page.locator('.bed-item').first().waitFor({ state: 'visible', timeout: 15000 }).catch(() => {});
  } else if (kind === 'detail') {
    await page.locator('.assessment-detail').waitFor({ state: 'visible', timeout: 15000 }).catch(() => {});
    await page.waitForTimeout(2500);
  } else {
    await page.locator('.el-card').first().waitFor({ state: 'visible', timeout: 15000 }).catch(() => {});
  }
}

async function main() {
  fs.mkdirSync(outDir, { recursive: true });
  const only = (process.env.YISMART_ONLY || '')
    .split(',')
    .map(item => item.trim())
    .filter(Boolean);
  const selected = only.length ? screenshots.filter(([name]) => only.includes(name)) : screenshots;
  const browser = await chromium.launch({
    headless: true,
    executablePath: process.env.CHROME_PATH || undefined,
  });

  if (!only.length) {
    const loginContext = await browser.newContext({
      viewport: { width: 1600, height: 1000 },
      deviceScaleFactor: 1,
    });
    const loginPage = await loginContext.newPage();
    await loginPage.goto(`${base}/login`, { waitUntil: 'domcontentloaded', timeout: 60000 });
    await loginPage.waitForTimeout(3500);
    await loginPage.screenshot({ path: path.join(outDir, 'login.png'), fullPage: true });
    await loginContext.close();
    console.log('captured login.png');
  }

  if (!token) {
    throw new Error('YISMART_TOKEN is required');
  }

  const context = await browser.newContext({
    viewport: { width: 1600, height: 1000 },
    deviceScaleFactor: 1,
  });
  await context.addCookies([{ name: 'Admin-Token', value: token, url: base }]);
  const page = await context.newPage();

  for (const [name, route, kind] of selected) {
    const url = `${base}${route}`;
    await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 60000 });
    await waitForPageReady(page, kind);
    const rows = await page.locator('.el-table__row').count().catch(() => 0);
    const title = await page.title().catch(() => '');
    await page.screenshot({ path: path.join(outDir, `${name}.png`), fullPage: true });
    console.log(`captured ${name}.png  rows=${rows}  title=${title}`);
  }

  await context.close();
  await browser.close();
  console.log(`screenshots saved to ${outDir}`);
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
