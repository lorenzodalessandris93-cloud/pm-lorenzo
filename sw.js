/* PM Lorenzo — service worker
   Tiene in cache il "guscio" dell'app (pagina, stili, icone) così si apre
   anche senza rete. I dati NON passano di qui: le chiamate a Supabase
   vanno sempre in rete, per non mostrare mai numeri vecchi come fossero
   aggiornati. Quando pubblichi una modifica, alza il numero di VERSIONE:
   il vecchio guscio viene buttato e l'app si aggiorna da sola. */

const VERSIONE = 'pm-lorenzo-v3';
const GUSCIO = [
  './',
  './index.html',
  './config.js',
  './manifest.webmanifest',
  './icons/icon-192.png',
  './icons/icon-512.png',
  './icons/icon-maskable-512.png',
  './icons/apple-touch-icon.png',
  './icons/favicon-32.png'
];

self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(VERSIONE)
      .then((c) => c.addAll(GUSCIO))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((chiavi) => Promise.all(chiavi.filter((k) => k !== VERSIONE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);
  // Tutto ciò che non sta su questo dominio (Supabase, Google, i font)
  // non viene mai servito dalla cache.
  if (url.origin !== self.location.origin) return;

  // La pagina: prima la rete, la cache solo se sei offline.
  if (req.mode === 'navigate') {
    e.respondWith(
      fetch(req)
        .then((r) => {
          const copia = r.clone();
          caches.open(VERSIONE).then((c) => c.put('./index.html', copia));
          return r;
        })
        .catch(() => caches.match('./index.html'))
    );
    return;
  }

  // File del guscio: prima la cache, per aprirsi all'istante.
  e.respondWith(
    caches.match(req).then((hit) => hit || fetch(req).then((r) => {
      if (r.ok) {
        const copia = r.clone();
        caches.open(VERSIONE).then((c) => c.put(req, copia));
      }
      return r;
    }).catch(() => hit))
  );
});
