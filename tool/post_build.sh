#!/bin/sh
# Retires Flutter's cleanup service worker: it navigates every open tab when it
# activates, which a returning visitor sees as the page reloading on its own.
set -e
cat > build/web/flutter_service_worker.js <<'JS'
'use strict';
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => {
  event.waitUntil(self.registration.unregister());
});
JS
echo "post_build: service worker neutralised"
