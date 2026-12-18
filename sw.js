// Network first: the app always loads the newest page when there's a connection,
// and falls back to the last copy it saw when the yard Wi-Fi drops.
const CACHE = 'vin-check-v1';
self.addEventListener('install', e => { self.skipWaiting(); e.waitUntil(caches.open(CACHE).then(c => c.addAll(['./', 'manifest.json', 'icon-192.png', 'icon-512.png']).catch(() => {}))); });
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET' || new URL(r.url).origin !== location.origin) return;
  if (r.mode !== 'navigate' && !/\/(manifest\.json|icon-\d+\.png)$/.test(new URL(r.url).pathname)) return;
  e.respondWith(
    fetch(r).then(res => {
      if (res.ok) { const copy = res.clone(); caches.open(CACHE).then(c => c.put(r.mode === 'navigate' ? './' : r, copy)); }
      return res;
    }).catch(() => caches.open(CACHE).then(c => c.match(r.mode === 'navigate' ? './' : r)).then(m => m || Response.error()))
  );
});
