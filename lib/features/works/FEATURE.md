# works

Finished-work gallery with a scroll-driven zoom stage and the existing full-screen lightbox.

- `WorksSection` measures its track's document position after layout and maps page scroll progress to a 2.6-viewport pinned track, including after viewport resizing.
- `WorksZoomStage` eases the board from a centered 0.36 scale to a full-stage board by 75% progress, then holds it for interaction.
- `WorksTitleOverlay` animates the section heading into the large ivory title over a subtle dark scrim.
- Cards keep normalized positions and rotations from `works_board_layout.dart`; mobile starts with eight compact cards and offers the remaining works below the released stage.
- `WorkPolaroid` owns hover state locally. Its scaled MouseRegion follows the enlarged card, while the keyed `Positioned` preserves each card's State during stack updates.
- Reveal staggering starts once after 5% scroll progress with a 60ms per-card delay; it is independent of later scroll and hover rebuilds.
- Cards ignore pointer input until 90% progress, then dispatch the existing `WorkOpened` intent to the unchanged Lightbox/Cubit flow.
- `Layout.reduceMotion` bypasses the pinned zoom and pins, showing the regular static gallery instead.
- No new packages; existing entities, use cases, cubit, state, and Lightbox behavior remain unchanged.
