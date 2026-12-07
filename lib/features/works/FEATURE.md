# works

Finished-work gallery displayed as Polaroid photographs on a seamless warm stone wall, with the existing scroll-driven zoom and Lightbox interaction.

- `WorksZoomStage` retains the existing 2.6-viewport pinned track, easing, camera movement, 75% zoom completion, 25% hold, and 90% interaction threshold.
- The stage uses a radial wall gradient (`#2E2724` center to `#120F0E` edges), a subtle vignette, and deterministic texture below 4% opacity.
- `WorkCollage` is transparent and has no board container, border, radius, or separate background; cards sit directly on the wall.
- `WorksTitleOverlay` is part of the transformed wall content, centered near the top at 7%, so it scales with the photos. It keeps the gold label, ivory Amiri display line, soft shadow, and short gold rule.
- Desktop and compact mobile layouts leave a clear title band; mobile still begins with eight cards and offers the rest below the released stage.
- Card reveal staggering, local hover state, keyed Positioned children, and the existing `WorkOpened` to Lightbox flow are unchanged.
- `Layout.reduceMotion` continues to bypass the pinned zoom and pins, showing the same wall, heading, and static gallery.
- No new packages; existing entities, use cases, cubit, state, and Lightbox behavior remain unchanged.
