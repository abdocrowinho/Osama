# Intro Feature

Scroll-driven, full-screen opening sequence for the one-page marble website.

## Structure
- `intro_section.dart`: owns the scroll track and pinned stage, reading the shared `ScrollOffsetScope`.
- `intro_math.dart`: easing, colors, clamping and scene phase calculations.
- `intro_scenes.dart`: immutable scene copy and image configuration.
- `content_scene.dart`: shared layout and transitions for service scenes.
- `intro_bookends.dart`: opening brand reveal and final brand scene.

## Integration
The intro is the first child of `SiteSection.home`, immediately before `HeroSection`. The existing home section key therefore remains at the very top of the page and all navigation continues to target the same key.

No new packages or controllers are used. The page's existing `ScrollOffsetScope` drives the intro.
