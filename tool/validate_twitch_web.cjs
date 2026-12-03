/**
 * Real Twitch/Supabase web validation. No routes, fake tokens, or mock responses.
 * Chromium stays visible for the account owner. Recording pauses during login/2FA.
 */
const fs = require('node:fs');
const path = require('node:path');
const { spawn, spawnSync } = require('node:child_process');
const { chromium } = require('../.dart_tool/web-e2e/node_modules/playwright');
const root = path.resolve(__dirname, '..');
const privateDir = path.join(root, '.dart_tool/web-e2e');
const evidence = path.join(root, 'entrega_u3/Evidencias');
const APP = 'http://localhost:3000';
const API = 'http://127.0.0.1:8080';
const AUTH_HOST = 'ahyvwepvaergvxopyfjt.supabase.co';
fs.mkdirSync(evidence, { recursive: true });
const statusFile = path.join(privateDir, 'status.json');
const reportFile = path.join(evidence, 'Twitch_Login_Web_Validacion.json');
const report = { stage: 'starting', real_authentication_verified: false, checks: {}, screenshots: [],
  recording: { width: 1920, height: 1080, fps: 20, credentials_recorded: false },
  started_at: new Date().toISOString() };
let privateUser = null, privateUid = null, games = [], meCount = 0, context, page, recorder;
let happyCapture = null, captureReady = false;
const delay = ms => new Promise(resolve => setTimeout(resolve, ms));
function save(stage) {
  if (stage) report.stage = stage;
  fs.writeFileSync(statusFile, JSON.stringify(report, null, 2) + '\n');
}
function safeError(error) {
  return String(error.message || error).split('\n')[0]
    .replace(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi, '[correo oculto]')
    .replace(/eyJ[A-Za-z0-9_.-]+/g, '[token oculto]')
    .replace(/(https?:\/\/[^?\s]+)\?[^\s]*/g, '$1?[parametros ocultos]').slice(0, 250);
}
async function waitFor(test, timeout = 60000) {
  const end = Date.now() + timeout;
  while (Date.now() < end) { if (await test()) return; await delay(150); }
  throw new Error('No se completó la etapa: ' + report.stage);
}
async function semantics() {
  try {
    const placeholders = page.locator('flt-semantics-placeholder');
    if (await placeholders.count()) await placeholders.evaluateAll(nodes => nodes.forEach(n => n.click()));
  } catch (_) {}
}
async function shot(name, options = {}) {
  await page.screenshot({ path: path.join(evidence, name), ...options });
  if (!report.screenshots.includes(name)) report.screenshots.push(name);
  save();
}
function dbFingerprint() {
  const sql = "SELECT count(*)::text || '|' || md5(coalesce(string_agg(to_jsonb(v)::text,'' ORDER BY id),'')) FROM videojuegos v; SELECT count(*) FROM compras;";
  const result = spawnSync('psql', ['-X', '-h', '::1', '-U', 'videojuegos_user',
    '-d', 'Tienda-videojuegos-venus', '-At', '-c', sql], { encoding: 'utf8' });
  if (result.status !== 0) throw new Error('No se pudo leer la huella de la base existente.');
  return result.stdout.trim();
}
class Recorder {
  constructor(cdp) { this.cdp = cdp; this.allowed = false; this.frame = null; this.written = 0; }
  async start() {
    this.output = path.join(privateDir, 'capture.partial.mp4');
    this.log = fs.openSync(path.join(privateDir, 'ffmpeg.log'), 'w');
    this.process = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y',
      '-f', 'image2pipe', '-vcodec', 'mjpeg', '-framerate', '20', '-i', 'pipe:0',
      '-an', '-vf', 'scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2',
      '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '19', '-pix_fmt', 'yuv420p',
      '-movflags', '+faststart', this.output], { stdio: ['pipe', 'ignore', this.log] });
    this.exit = new Promise(resolve => this.process.once('exit', resolve));
    this.process.stdin.on('error', () => {});
    this.cdp.on('Page.screencastFrame', event => {
      if (this.allowed) this.frame = Buffer.from(event.data, 'base64');
      this.cdp.send('Page.screencastFrameAck', { sessionId: event.sessionId }).catch(() => {});
    });
    this.timer = setInterval(() => {
      if (this.allowed && this.frame && this.process.stdin.writable && !this.process.stdin.writableNeedDrain) {
        this.process.stdin.write(this.frame); this.written++;
      }
    }, 50);
    await this.cdp.send('Page.startScreencast', { format: 'jpeg', quality: 90,
      maxWidth: 1920, maxHeight: 1080, everyNthFrame: 1 });
  }
  pause() { this.allowed = false; this.frame = null; }
  async resume() {
    this.frame = null; this.allowed = true;
    // Force a fresh frame after privacy masks or a navigation.
    try { await this.cdp.send('Page.stopScreencast'); } catch (_) {}
    await this.cdp.send('Page.startScreencast', { format: 'jpeg', quality: 90,
      maxWidth: 1920, maxHeight: 1080, everyNthFrame: 1 });
  }
  async finish(complete) {
    this.pause(); clearInterval(this.timer);
    try { await this.cdp.send('Page.stopScreencast'); } catch (_) {}
    this.process.stdin.end();
    const code = await this.exit; fs.closeSync(this.log);
    if (code !== 0 || this.written === 0) throw new Error('FFmpeg no finalizó la grabación.');
    const name = complete ? 'Twitch_Login_Web_Demostracion.mp4' : 'Twitch_Login_Web_Parcial.mp4';
    fs.copyFileSync(this.output, path.join(evidence, name));
    report.video = name; report.recording.frames = this.written;
  }
}
async function masksFor(locators) {
  const boxes = [];
  for (const locator of locators) {
    for (let i = 0; i < await locator.count(); i++) {
      const box = await locator.nth(i).boundingBox();
      if (box && box.width > 0 && box.height > 0) boxes.push(box);
    }
  }
  await page.evaluate(boxes => {
    document.querySelectorAll('[data-venus-privacy]').forEach(n => n.remove());
    for (const box of boxes) {
      const n = document.createElement('div');
      n.setAttribute('data-venus-privacy', 'true');
      Object.assign(n.style, { position: 'fixed', left: Math.max(0, box.x - 3) + 'px',
        top: Math.max(0, box.y - 2) + 'px', width: (box.width + 6) + 'px',
        height: (box.height + 4) + 'px', background: '#172b3a', borderRadius: '3px',
        zIndex: '2147483647', pointerEvents: 'none' });
      document.body.appendChild(n);
    }
  }, boxes);
}
async function clearMasks() {
  await page.evaluate(() => document.querySelectorAll('[data-venus-privacy]').forEach(n => n.remove()));
}
async function appReturned() {
  await semantics();
  await waitFor(async () => {
    await semantics();
    return report.checks.backend_role_cliente && games.length > 0 &&
      await page.getByText('Mi cuenta', { exact: true }).count() > 0;
  }, 120000);
  if (!report.checks.real_supabase_exchange) throw new Error('No se observó el intercambio real con Supabase.');
  if (!report.checks.happy_rendered) throw new Error('No se observó happy en el robot original.');
}
async function validateAfterLogin(baseline) {
  save('verifying_catalog');
  await appReturned();
  report.real_authentication_verified = true;
  report.checks.real_catalog = games.length >= 11 && privateUid && report.checks.backend_role_cliente;
  report.catalog_count = games.length;
  await shot('04_catalogo_real.png');
  await delay(2000);
  await page.getByRole('button', { name: 'Agregar al carrito', exact: true }).first().click();
  await delay(2200);
  await page.getByText('Carrito', { exact: true }).first().click();
  await page.getByText('Tu carrito', { exact: true }).waitFor();
  report.checks.cart_available = await page.getByRole('button', { name: 'Pagar', exact: true }).count() > 0;
  await shot('05_carrito_real.png'); await delay(2000);

  save('verifying_chatbot');
  await page.getByText('Catálogo', { exact: true }).first().click();
  await page.getByRole('button', { name: /Cambiar posición del robot/ }).click();
  const input = page.getByRole('textbox', { name: /Pregunta sobre videojuegos/ });
  await input.waitFor({ timeout: 20000 });
  report.checks.chatbot_access = true;
  await input.fill('Muéstrame juegos disponibles por menos de 500 pesos.');
  await page.getByRole('button', { name: 'Enviar mensaje', exact: true }).click();
  await waitFor(() => report.chatbot_response_status !== undefined, 60000);
  if (report.chatbot_response_status !== 200) {
    report.limitations = ['El chatbot recibió HTTP ' + report.chatbot_response_status + ' del servicio real.'];
  }
  await delay(1000); await shot('06_chatbot_real.png'); await delay(2000);

  save('verifying_profile');
  recorder.pause(); captureReady = false;
  await page.getByText('Mi cuenta', { exact: true }).first().click();
  await page.getByText('Información de la cuenta', { exact: true }).waitFor();
  report.checks.profile_email_matches = !!privateUser.email &&
    await page.getByText(privateUser.email, { exact: true }).count() > 0;
  await page.getByText('Información de la cuenta', { exact: true }).click();
  await delay(350);
  report.checks.profile_uid_matches = await page.getByText('UID: ' + privateUid, { exact: true }).count() > 0;
  const sensitive = [page.getByText('UID: ' + privateUid, { exact: true })];
  if (privateUser.email) sensitive.push(page.getByText(privateUser.email, { exact: true }));
  await masksFor(sensitive);
  captureReady = true; await recorder.resume();
  await shot('07_perfil_real_datos_ocultos.png'); await delay(3000);

  save('verifying_session_persistence');
  recorder.pause(); captureReady = false;
  await page.getByText('Catálogo', { exact: true }).first().click();
  await clearMasks(); captureReady = true; await recorder.resume();
  const previousMe = meCount;
  await page.reload({ waitUntil: 'domcontentloaded' });
  await semantics();
  await waitFor(async () => {
    await semantics();
    return meCount > previousMe && await page.getByText('Mi cuenta', { exact: true }).count() > 0;
  }, 120000);
  report.checks.session_persists_after_reload = true;
  await shot('08_sesion_persistida.png'); await delay(1500);

  save('verifying_logout');
  recorder.pause(); captureReady = false;
  await page.getByText('Mi cuenta', { exact: true }).first().click();
  await delay(300);
  await masksFor(privateUser.email ? [page.getByText(privateUser.email, { exact: true })] : []);
  captureReady = true; await recorder.resume(); await delay(500);
  await page.getByText('Cerrar sesión', { exact: true }).click();
  await page.getByRole('button', { name: 'Continuar con Twitch', exact: true }).waitFor({ timeout: 30000 });
  await clearMasks();
  report.checks.logout_returns_to_login = true;
  report.checks.local_session_cleared = await page.evaluate(() => !Object.keys(localStorage)
    .filter(k => k.includes('sb-ahyvwepvaergvxopyfjt-auth-token'))
    .some(k => { const value = localStorage.getItem(k); return value && value !== 'null'; }));
  await page.reload({ waitUntil: 'domcontentloaded' }); await semantics();
  await waitFor(async () => {
    await semantics();
    return await page.getByRole('button', { name: 'Continuar con Twitch', exact: true }).count() > 0;
  });
  report.checks.stays_logged_out_after_reload = true;
  report.checks.backend_requires_auth_after_logout = await page.evaluate(async api => {
    return (await fetch(api + '/auth/me')).status === 401;
  }, API);
  await shot('09_cierre_sesion_real.png'); await delay(2000);
  report.checks.existing_data_preserved = dbFingerprint() === baseline;
  const required = ['real_supabase_exchange', 'backend_role_cliente', 'happy_rendered',
    'real_catalog', 'cart_available', 'chatbot_access', 'profile_email_matches',
    'profile_uid_matches', 'session_persists_after_reload', 'logout_returns_to_login',
    'local_session_cleared', 'stays_logged_out_after_reload',
    'backend_requires_auth_after_logout', 'existing_data_preserved'];
  if (!required.every(key => report.checks[key])) throw new Error('Hay comprobaciones reales pendientes.');
  await recorder.finish(true); recorder = null;
  save('complete');
  fs.writeFileSync(reportFile, JSON.stringify(report, null, 2) + '\n');
}
(async () => {
  const baseline = dbFingerprint();
  context = await chromium.launchPersistentContext(path.join(privateDir, 'profile'), {
    headless: false, viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1,
    locale: 'es-MX', timezoneId: 'America/Mexico_City', args: ['--window-size=1920,1170', '--remote-debugging-address=127.0.0.1', '--remote-debugging-port=9222']
  });
  page = context.pages()[0] || await context.newPage();
  page.on('console', async message => {
    const value = message.text();
    if (value.includes('VenusRobot stage=happy_rendered')) {
      report.checks.happy_rendered = true; save();
      if (captureReady && !happyCapture) {
        happyCapture = delay(250).then(() => shot('03_robot_happy_real.png')).catch(() => {});
      }
    }
  });
  page.on('response', async response => {
    try {
      const url = new URL(response.url());
      if (url.hostname === AUTH_HOST && url.pathname === '/auth/v1/token' && response.status() === 200) {
        const data = await response.json();
        if (data.user && data.user.app_metadata && data.user.app_metadata.provider === 'twitch') {
          privateUser = data.user;
          report.checks.real_supabase_exchange = true; save();
        }
      }
      if (url.origin === API && url.pathname === '/auth/me' && response.status() === 200) {
        const data = await response.json(); meCount++;
        privateUid = data.uid;
        report.checks.backend_role_cliente = data.role === 'CLIENTE' && data.canManageCatalog === false &&
          typeof data.uid === 'string' && data.uid.startsWith('twitch:');
        report.server_role = data.role; save();
      }
      if (url.origin === API && url.pathname === '/videogames' && response.status() === 200) {
        const data = await response.json(); if (Array.isArray(data)) games = data;
      }
      if (url.origin === API && url.pathname === '/assistant/messages') {
        report.chatbot_response_status = response.status();
        if (response.status() === 200) report.chatbot_source = (await response.json()).source;
        save();
      }
    } catch (_) { /* No response bodies, credentials or full URLs are logged. */ }
  });
  const cdp = await context.newCDPSession(page);
  recorder = new Recorder(cdp); await recorder.start();
  page.on('framenavigated', frame => {
    if (frame !== page.mainFrame()) return;
    const url = new URL(page.url());
    if (url.origin === APP && captureReady) recorder && recorder.resume().catch(() => {});
    else if (url.origin !== APP) recorder && recorder.pause();
  });
  await page.goto(APP + '/', { waitUntil: 'domcontentloaded', timeout: 90000 });
  await waitFor(async () => { await semantics();
    return await page.getByRole('button', { name: 'Continuar con Twitch', exact: true }).count() > 0; });
  captureReady = true; await recorder.resume();
  save('login_ready'); await shot('01_venus_play_web.png'); await delay(2500);
  await page.getByRole('button', { name: 'Continuar con Twitch', exact: true }).click();
  await page.waitForURL(url => /(^|\.)twitch\.tv$/.test(url.hostname), { timeout: 60000 });
  recorder.pause(); captureReady = false;
  report.checks.official_twitch_page = true;
  report.official_authorization_host = new URL(page.url()).hostname;
  await page.waitForTimeout(2500);
  await masksFor([page.locator('input')]);
  await recorder.resume();
  await shot('02_twitch_oficial.png'); await delay(2500);
  recorder.pause();
  await clearMasks();
  captureReady = true;
  save('awaiting_user_twitch');
  console.log('WAITING_FOR_TWITCH_OWNER: navegador visible; grabación pausada para credenciales, 2FA o consentimiento.');
  await page.waitForURL(url => url.origin === APP, { timeout: 45 * 60 * 1000 });
  await recorder.resume();
  save('returned_to_flutter');
  await validateAfterLogin(baseline);
  console.log('REAL_TWITCH_WEB_VALIDATION_COMPLETE');
  await context.close();
})().catch(async error => {
  report.error = safeError(error); report.stage = 'blocked_or_failed';
  if (recorder) { try { await recorder.finish(false); } catch (_) {} }
  save(); fs.writeFileSync(reportFile, JSON.stringify(report, null, 2) + '\n');
  console.error('WEB_VALIDATION_PENDING: ' + report.error);
  // Leave the browser visible for an indispensable user action or diagnosis.
  process.exitCode = 1;
});
