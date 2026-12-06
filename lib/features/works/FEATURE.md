# works

Gallery of finished-work photos presented as a pinned Polaroid board, with the existing full-screen lightbox.

- `WorksSection` keeps the section heading and binds the current `WorksCubit` state to `WorkCollage`.
- `WorkCollage` replaces the former responsive grid with a warm dark board and fixed, normalized layouts from `works_board_layout.dart`.
- Desktop uses a layered scatter layout with stable rotations and z-order. Hover raises the selected Polaroid, straightens and scales it; tapping still dispatches `WorkOpened` to the existing cubit.
- Mobile uses a two-column overlapping layout, initially showing up to eight works with a "شاهد المزيد" toggle.
- Images use the existing compact `Assets.work(number)` WebP assets through `LazyPhoto`.
- Cards reveal once with a 60ms stagger. `Layout.reduceMotion` disables entrance and hover motion.
- `Lightbox`, entities, use cases, state, and cubit behavior remain unchanged.
