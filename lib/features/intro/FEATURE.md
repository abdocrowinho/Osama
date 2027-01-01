# Intro Feature

The intro is a full-screen, eight-slide overlay. Input advances or reverses exactly one slide; it never scrubs a progress track.

## Structure
- `intro_section.dart` and `intro_section_frame.dart`: own slide/release animation, input handling, mouse parallax and slide composition
- `presentation/intent`, `presentation/state`, `presentation/cubit`: MVI step eligibility and the idle/animating/released phases; animation controllers and interpolation stay in the view
- `intro_pose.dart` and `intro_slide_transition.dart`: slide-to-slide directions and the keyed, transform-only slide layers
- `intro_input_gate.dart`: 170ms armed input gate that collapses trackpad momentum into one step
- `intro_indicators.dart`: read-only eight-step marker and animated opening hint
- `intro_reveal.dart`: one entrance step (fade, offset, turn, scale) driven by the owning slide's controller
- `intro_idle_motion.dart`: transform-only idle motion that freezes in place when the slide is inactive
- `intro_background.dart`, `intro_bg_painters.dart`, and `intro_bg_spec.dart`: per-slide animated dark backgrounds, cached shaders and path metrics, deterministic reduced-count marble dust, HSL palette and background-only mouse/transition parallax; each live slide owns its elapsed-time ticker, resets when it becomes inactive, and respects reduced motion and TickerMode
- `intro_slide.dart`: one slide; owns its entrance controller and background ticker, restarts them when it becomes active and stops them when it leaves
- `content_scene.dart`, `intro_visual.dart` and `intro_copy.dart`: service slides (image and text side by side; the finishing slide has the machine on the left); the image enters first and the text follows
- `intro_bookends.dart`: opening and closing slab rows (two slabs on mobile) with the title below
- `intro_scenes.dart`: the six existing service-scene content definitions and asset references

## Page integration
`SitePage` restores an `osama_intro_seen_v1` flag from persistent preferences before showing the intro. First-time visitors see the full-screen overlay; completing it, using the skip control beside the brand, or navigating to another section marks it as seen. Returning visitors go directly to the site. Once released, the intro is removed for the rest of the session and cannot be re-entered through scrolling or Home navigation. Other navigation actions release the overlay before scrolling to their section.

## Motion and input
Only a `completed` status ends a transition (`forward(from: 0)` reports `dismissed` first). The view owns a single 1150ms slide controller and a 950ms release controller. The Cubit only validates one-step transitions and phase changes. Wheel, trackpad, keyboard and touch gestures map to one next/previous intent. The input gate rearms only after 170ms without another event. Reduced motion uses a 250ms fade for slide and release transitions.

The background uses the fixed dark green-black palette regardless of the site theme. Each slide receives its own floor hue, animated radial glows, mouse-follow spot, progressive marble veins, outlined slide number and deterministic dust; the finishing slide alone gets the moving light sweep. Reduced motion keeps the floor, centered glows, full veins and static number while disabling the ticker, dust, sweep and mouse parallax.

Intro image assets are precached in `didChangeDependencies` using a viewport- and device-pixel-ratio-sized decode width; marble, machine and copy content use independent repaint boundaries, while slide animation rebuilds only the keyed transform layers. Mouse input affects only the background painter, never marble, machine or copy. Keyed slide states survive the transition's top/under layer swap, so an incoming reveal is not restarted when the transition ends. Only the outgoing and incoming slides are built during a transition, and one slide when idle. No new packages are used.

- The intro typography uses the app-wide Alexandria family; the highlighted copy and indicators read the current theme accent.
