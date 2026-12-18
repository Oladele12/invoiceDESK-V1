/* Invoice Desk service worker: makes the app open offline. Bump VERSION when you upload a new build. */
var VERSION='invoice-desk-v8';
var CORE=['./','index.html','config.js','manifest.webmanifest','icons/icon-192.png','icons/icon-512.png','icons/apple-touch-icon.png','fonts/bricolage-grotesque-latin-500-normal.woff2','fonts/bricolage-grotesque-latin-700-normal.woff2','fonts/instrument-serif-latin-400-italic.woff2','fonts/geist-latin-400-normal.woff2','fonts/geist-latin-500-normal.woff2','fonts/geist-latin-600-normal.woff2','fonts/geist-mono-latin-400-normal.woff2','fonts/geist-mono-latin-500-normal.woff2'];
self.addEventListener('install',function(e){e.waitUntil(caches.open(VERSION).then(function(c){return c.addAll(CORE)}).then(function(){return self.skipWaiting()}))});
self.addEventListener('activate',function(e){e.waitUntil(caches.keys().then(function(k){return Promise.all(k.filter(function(x){return x!==VERSION}).map(function(x){return caches.delete(x)}))}).then(function(){return self.clients.claim()}))});
self.addEventListener('fetch',function(e){
  var r=e.request,u=new URL(r.url);
  if(r.method!=='GET'||u.origin!==location.origin)return;   /* never touch Supabase or Google Fonts requests */
  if(u.pathname.endsWith('/admin.html'))return;               /* admin page always live */
  if(r.mode==='navigate'||u.pathname.endsWith('/config.js')){ /* network first so updates arrive, cache as fallback */
    e.respondWith(fetch(r).then(function(res){var c=res.clone();caches.open(VERSION).then(function(x){x.put(r,c)});return res}).catch(function(){return caches.match(r).then(function(m){return m||caches.match('index.html')})}));
    return;
  }
  e.respondWith(caches.match(r).then(function(m){return m||fetch(r).then(function(res){if(res.ok){var c=res.clone();caches.open(VERSION).then(function(x){x.put(r,c)})}return res})}));
});
