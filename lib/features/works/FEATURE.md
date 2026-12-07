# works

Finished-work gallery with a scroll-driven zoom stage and the existing full-screen lightbox.

- `WorksSection` measures its stable document start and maps scroll progress to a 2.6-viewport pinned track.
- `WorksZoomStage` eases the board from a centered 0.36 scale to a full-stage board by 75% progress, then holds it for interaction.
- `WorksTitleOverlay` animates the section heading into the large ivory title over a subtle dark scrim.
- Cards keep normalized positions and rotations from `works_board_layout.dart`; mobile starts with eight compact cards and offers the remaining works below the released stage.
- `WorkPolaroid` owns hover state locally. The keyed `Positioned` preserves each card's State during layout changes, and reveal staggering is triggered once by scroll progress.
- At 90% progress cards become interactive and continue dispatching the existing `WorkOpened` intent to the unchanged Lightbox/Cubit flow.
- `Layout.reduceMotion` bypasses the pinned zoom and pins, showing the regular static gallery instead.
- No new packages; existing entities, use cases, cubit, state, and Lightbox behavior remain unchanged.
