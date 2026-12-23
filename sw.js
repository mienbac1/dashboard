// Service worker Trainer Hub MB1: chỉ cache giao diện (HTML, JS, icon).
// Không cache dữ liệu Supabase hay robot TikTok: số liệu luôn lấy mới từ mạng.
const CACHE = 'mb1-shell-v3';
const SHELL = ['./', './index.html', './config.js', './local-db.js', './manifest.webmanifest',
  './icons/icon-192.png', './icons/icon-512.png', './icons/apple-touch-icon.png'];
self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // Dữ liệu: không bao giờ cache
  if (url.hostname.endsWith('supabase.co') || url.pathname.includes('/tiktok/data/')) return;
  const sameOrigin = url.origin === self.location.origin;
  const isLib = url.hostname === 'cdn.jsdelivr.net' || url.hostname.endsWith('gstatic.com') || url.hostname === 'fonts.googleapis.com';
  if (!sameOrigin && !isLib) return;
  // Mạng trước, mất mạng thì dùng bản đã lưu (để luôn nhận bản giao diện mới nhất)
  // cache:'no-cache' = luôn hỏi lại máy chủ, tránh bản cũ 10 phút của GitHub Pages
  e.respondWith(fetch(req, sameOrigin ? { cache: 'no-cache' } : undefined).then(res => {
    if (res.ok && (sameOrigin || isLib)) { const cp = res.clone(); caches.open(CACHE).then(c => c.put(req, cp)); }
    return res;
  }).catch(() => caches.match(req).then(r => r || (req.mode === 'navigate' ? caches.match('./index.html') : Response.error()))));
});
