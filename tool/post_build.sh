#!/bin/sh
# Ships a worker that only releases old ones: it clears the caches and
# unregisters itself, and never navigates the open tabs (that reload loop is
# what a stuck phone sees as an endless spinner).
set -e
for name in flutter_service_worker.js sw.js; do
  cat > "build/web/$name" <<'JS'
'use strict';
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    try {
      const keys = await caches.keys();
      await Promise.all(keys.map((key) => caches.delete(key)));
    } catch (e) {}
    try {
      await self.registration.unregister();
    } catch (e) {}
  })());
});
self.addEventListener('fetch', () => {});
JS
done
echo "post_build: cleanup worker at flutter_service_worker.js and sw.js"
