// Offline cache - lets the game work without internet after the first visit
const CACHE = 'botla-fight-20261226025241';
const FILES = ["./","index.html","manifest.webmanifest","icons/icon-192.png","icons/icon-512.png","assets/abir_idle.png","assets/abir_block.png","assets/abir_hurt.png","assets/apex_idle.png","assets/apex_punch.png","assets/apex_kick.png","assets/apex_block.png","assets/careerend_idle.png","assets/careerend_punch.png","assets/careerend_kick.png","assets/careerend_block.png","assets/farabe_idle.png","assets/farabe_punch.png","assets/farabe_kick.png","assets/farabe_block.png","assets/farabe_hurt.png","assets/farabe_special.png","assets/gem_idle.png","assets/gem_block.png","assets/jonathan_idle.png","assets/jonathan_punch.png","assets/jonathan_kick.png","assets/jonathan_block.png","assets/jonathan_hurt.png","assets/jonathan_special.png","assets/panda_idle.png","assets/panda_punch.png","assets/panda_kick.png","assets/panda_block.png","assets/panda_hurt.png","assets/panda_special.png","assets/arena.jpg","assets/panda_voice.wav","assets/fight_voice.m4a"];
self.addEventListener('install', e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES))); self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k))))); self.clients.claim(); });
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  const u = new URL(e.request.url);
  if (u.origin !== self.location.origin) return;
  if (e.request.mode === 'navigate') {
    e.respondWith(fetch(e.request).then(r => { const cl = r.clone(); caches.open(CACHE).then(c => c.put(e.request, cl)); return r; }).catch(() => caches.match('index.html')));
    return;
  }
  e.respondWith(caches.match(e.request, { ignoreSearch: true }).then(r => r || fetch(e.request)));
});