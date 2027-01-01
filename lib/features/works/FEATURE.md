# Works

A gallery of all finished-work photos. It reuses the existing WorksCubit, WorkOpened intent, WorkItem entity, LazyPhoto/WebP assets, and Lightbox.

## Presentation

- The section background is exactly `context.palette.background`, matching ServicesSection and the rest of the page. There is no board, gradient, frame, border, or separate wall color.
- `WorksHeading` stays above the clipped image window and outside every camera transform. Its Arabic label and display title align to the right in RTL; the title scales from 34 to 78 px with viewport width.
- `WorksStage` owns the stage: the desktop wall renders in normal document flow, the mobile stage keeps its pinned track. It measures the section's document position and height once and subscribes to the existing ScrollOffsetScope notifier without rebuilding the card tree on each scroll tick.
- Desktop has no scroll track. The section is the heading plus the image window plus section spacing, so the page scroll is the only scroll in it and the wall scrolls past at document speed.
- The mobile track is `(1 + (n - 1) × 0.55) × viewportHeight` and its stage stays pinned while the camera pans card to card.
- The desktop image window is the block under the heading; the mobile image window starts at 25% of the pinned stage. Only the world inside this window is translated/scaled; the heading stays outside the camera transform.
- On desktop, the camera zoom starts once when the Works section first enters the viewport and completes on its own 1.4-second animation, even if scrolling stops. It does not replay on later visits. Mobile camera movement remains scroll-driven.

## Layout and camera

- `works_layout.dart` contains deterministic, pure desktop/mobile layout functions, stable signed hash jitter, the alternating mobile layout, and shared easing/lerp helpers.
- Desktop world height equals the image-window height. Its serpentine grid chooses columns from the viewport aspect ratio and shrinks cards only when their rotated bounds would exceed their grid cell.
- Desktop card bounds include rotation around the top-center pin anchor. `test/features/works/works_layout_test.dart` checks that all 16 cards fit inside the image window at 1920×1080, 2560×1440, 1366×768, 1024×768, and 800×600.
- Desktop camera scale animates from 0.6 to 1.0 with a centered starting position. Once zoom completes there is no additional vertical pan. Mobile scale remains 1.0 and its camera follows the alternating cards based on scroll.
- `WorksWorld` is passed as a stable child to the camera progress builder and is wrapped in RepaintBoundary. Camera animation does not rebuild the polaroid tree. On desktop the threads draw on that same camera animation, so cards and threads complete together; on mobile the thread reveal stays scroll-driven.
- `WorksThreadsPainter` draws the five-color pin palette with quadratic Bézier paths and reveals each thread progressively using PathMetric.
- The desktop interaction gate opens only after camera scale exceeds 0.95. Mobile has tap interaction without hover.

## Cards and reduced motion

- `WorkPolaroid` uses the photo returned by `works-list` through `LazyPhoto` and delegates its shared visual shell to core `PinnedMediaCard`. The shared shell owns the 5:4 media window, frosted surface, caption, glossy pin, rotation, tap, and responsive hover treatment.
- Hovered cards move to the top of the existing Stack with stable keys, so their state is preserved and the same card animates in place. No duplicate hover overlay or opacity hiding is used.
- Rotation and hover scale are both anchored at the top-center pin. The pin is outside the scale, the hover scale is 1.12, and MouseRegion tracks the resting rotated/unscaled card bounds to avoid edge flicker.
- Tapping any card dispatches the existing `WorkOpened(number)`; Lightbox and its navigation/close behavior are unchanged.
- With reduceMotion enabled, the pinned track and camera are bypassed. The gallery is rendered in normal flow, with a desktop grid or compact alternating mobile column, complete threads, no pins, and hover/tap still enabled.
- No new packages; the `WorkItem` entity and `WorkDto` response parsing remain unchanged.
## Standalone gallery

- The standalone page uses the shared pinned `SiteScaffold` and the shared responsive `ResponsiveSliverGrid`.
- Installation filters appear only on the standalone `WorksFullPage`, where the shared core `SegmentedChips<T>` filters the grid. The home preview remains unfiltered and makes no filter requests.
- Its builder creates simple image/name cards lazily, with a `RepaintBoundary` per card; the existing `WorkOpened` and `Lightbox` flow is retained.
- The home preview is capped by the shared `homePreviewItemCount` constant.

- The standalone works grid uses the shared core `MediaGridCard`; no feature-specific duplicate grid card remains.

## API integration

- Requests use the shared injected `WebServices` client. Repository instances are registered centrally and reused by home and standalone views; feature widgets no longer create or close HTTP clients.

## Theme

- The Works home section is rendered on the alternate static marble background; its card/photo presentation and layout remain unchanged.
