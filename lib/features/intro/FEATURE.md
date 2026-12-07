# Intro Feature

The intro is a full-screen, eight-slide overlay. Input advances or reverses exactly one slide; it never scrubs a progress track.

## Structure
- `intro_section.dart`: owns the slide and release animation controllers, pointer/trackpad/keyboard/touch input, smoothed mouse parallax, progress markers and the opening hint
- `presentation/intent`, `presentation/state`, `presentation/cubit`: MVI step eligibility and the idle/animating/released phases; animation controllers and interpolation stay in the view
- `intro_pose.dart` and `intro_slide_transition.dart`: slide directions, palette, easing, pose calculation and isolated layer transforms
- `intro_input_gate.dart`: 170ms armed input gate that collapses trackpad momentum into one step
- `intro_indicators.dart`: read-only eight-step marker and animated opening hint
- `intro_delayed_reveal.dart`: timed opening-letter and tagline reveals
- `intro_staggered_copy.dart` and `intro_idle_motion.dart`: live text reveal and subtle idle movement
- `intro_background.dart`, `intro_bg_painters.dart`, and `intro_bg_spec.dart`: per-slide animated dark backgrounds, cached shaders/text/path metrics, deterministic marble dust, HSL palette and parallax offsets; the shared elapsed-time ticker repaints only visible slide backgrounds and pauses on release, reduced motion, or app inactivity
- `intro_slide.dart`: one isolated slide layer
- `content_scene.dart` and `finishing_scene.dart`: service slides and the floor-polisher scene
- `intro_bookends.dart`: opening identity reveal and closing brand scene
- `intro_scenes.dart`: the six existing service-scene content definitions and asset references

## Page integration
`SitePage` keeps the regular site scroll view at offset zero under a `Positioned.fill` intro overlay. Scrolling is disabled until the final slide releases upward. After release, the page scrolls normally. Scrolling upward at page offset <= 2 re-enters the final slide; the Home navigation action re-enters at slide zero. Other navigation actions release the overlay before scrolling to their section.

## Motion and input
The view owns a single 1150ms slide controller and a 950ms release controller. The Cubit only validates one-step transitions and phase changes. Wheel, trackpad, keyboard and touch gestures map to one next/previous intent. The input gate rearms only after 170ms without another event. Reduced motion uses a 250ms fade for slide and release transitions.

The background uses the fixed dark green-black palette regardless of the site theme. Each slide receives its own floor hue, animated radial glows, mouse-follow spot, progressive marble veins, outlined slide number and deterministic dust; the finishing slide alone gets the moving light sweep. Reduced motion keeps the floor, centered glows, full veins and static number while disabling the ticker, dust, sweep and mouse parallax.

No new packages are used. Existing scene copy and IntroAssets image paths are retained.
