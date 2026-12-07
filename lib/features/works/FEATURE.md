# Works

A scroll-driven, pinned gallery of all finished-work photos. It reuses the existing WorksCubit, WorkOpened intent, WorkItem entity, LazyPhoto/WebP assets, and Lightbox.

## Presentation

- The section background is exactly `context.palette.background`, matching ServicesSection and the rest of the page. There is no board, gradient, frame, border, or separate wall color.
- `WorksHeading` stays above the clipped image window and outside every camera transform. Its right-aligned label is `٠٣ — أعمالنا`; the display title scales from 34 to 78 px with viewport width.
- `WorksStage` owns the long track, pinned viewport stage, stable document-position measurement, and scroll progress. It subscribes to the existing ScrollOffsetScope notifier without rebuilding the card tree on each scroll tick.
- The desktop track is 4.3 viewport heights. The mobile track is `(1 + (n - 1) × 0.55) × viewportHeight`.
- The image window starts at 31% of the stage on desktop and 25% on mobile. Only the world inside this window is translated/scaled; the heading remains fixed.

## Layout and camera

- `works_layout.dart` contains deterministic, pure desktop/mobile layout functions, stable signed hash jitter, the alternating mobile layout, and shared easing/lerp helpers.
- Desktop card positions use a serpentine grid. The card bounding boxes include rotation; `test/features/works/works_layout_test.dart` checks all 16 cards at 1920×1080, 2560×1440, 1366×768, 1024×768, and 800×600.
- `works_camera.dart` contains the desktop zoom-and-downward camera and the mobile alternating-card camera. Desktop scale is clamped to 0.6–1.0; mobile scale remains 1.0.
- `WorksWorld` is passed as a stable child to the progress builder and is wrapped in RepaintBoundary. The progress notifier only updates the camera and the thread painter; it does not rebuild the polaroid tree.
- `WorksThreadsPainter` draws the five-color pin palette with quadratic Bézier paths and reveals each thread progressively using PathMetric.
- The desktop interaction gate opens only after camera scale exceeds 0.95. Mobile has tap interaction without hover.

## Cards and reduced motion

- `WorkPolaroid` uses the small WebP asset through `Assets.work(number)` and `LazyPhoto`. It keeps a 1.18 image ratio, warm paper surface, 22 px caption area, 12 px radial pin, and local ValueNotifier hover state.
- The hovered card is mirrored into a final, IgnorePointer overlay layer, preserving its original keyed state while ensuring it paints above every other card. MouseRegion stays inside the scale transform to prevent edge flicker.
- Tapping any card dispatches the existing `WorkOpened(number)`; Lightbox and its navigation/close behavior are unchanged.
- With reduceMotion enabled, the pinned track and camera are bypassed. The gallery is rendered in normal flow, with a desktop grid or compact alternating mobile column, complete threads, no pins, and hover/tap still enabled.
- No new packages; domain entities, use cases, repositories, cubit, and state are unchanged.
