# Core widgets

- `SegmentedChips<T>` is the shared generic ChoiceChip group and reads its colors from `AppPalette`.
- `ResponsiveSliverGrid<T>` provides lazy responsive grid children and wraps every card in a `RepaintBoundary`.
- `MediaGridCard` is the shared image/title/subtitle/badge card used by standalone works and clip grids.
- `SiteScaffold` supplies the pinned site navigation and handles returning from a standalone page to a requested home section.
- `homePreviewItemCount` is the single fixed count for home-section previews.

- `MarbleBackground` paints the static, clipped marble-vein motif behind each home section with cached SVG paths and a `RepaintBoundary`; its palette follows light/dark theme colors.
