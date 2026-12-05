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

# --- No Google host at runtime -------------------------------------------
# CanvasKit and the font fallback service ship with the site, so a network
# that blocks or throttles gstatic still gets a page that opens.
CK=/tmp/flutter/bin/cache/flutter_web_sdk/canvaskit
rm -rf build/web/canvaskit
mkdir -p build/web/canvaskit/chromium
cp "$CK/canvaskit.js" "$CK/canvaskit.wasm" build/web/canvaskit/
cp "$CK/chromium/canvaskit.js" "$CK/chromium/canvaskit.wasm" build/web/canvaskit/chromium/
python3 - <<'PY'
import pathlib
p = pathlib.Path('build/web/flutter_bootstrap.js')
s = p.read_text()
i = s.index('_flutter.loader.load(')
s = s[:i] + '''_flutter.loader.load({
  config: {
    canvasKitBaseUrl: "canvaskit/",
    fontFallbackBaseUrl: "fonts/"
  }
});
'''
p.write_text(s)
print('post_build: loader config -> local canvaskit + fonts')
PY
