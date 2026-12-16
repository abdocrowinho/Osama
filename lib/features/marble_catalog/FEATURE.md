# Marble catalog

The home section and standalone catalog share the catalog cubit, repository, origin filter, search, and marble card. The origin chips are rendered by the generic core `SegmentedChips<T>` widget.

The standalone catalog uses `SiteScaffold` and `ResponsiveSliverGrid` so cards are built lazily. The home preview count is controlled by the shared `homePreviewItemCount` constant. Filtering remains in `MarbleCatalogCubit` and its use-case/repository flow.

- The standalone filter/search controls are wrapped in `SliverToBoxAdapter` so they mount correctly inside the catalog's sliver scroll view on desktop and mobile.

## API integration

- Requests use the shared injected `WebServices` client. Repository instances are registered centrally and reused by home and standalone views; feature widgets no longer create or close HTTP clients.

## Marble card presentation

- Catalog images use a centered square viewport with `BoxFit.contain`; the viewport is narrower than the card when needed, so side gutters are removed without stretching or cropping the photo.
- Cards keep the inquiry and details actions together in a bottom-aligned row.
- Cards and details omit displayed prices, disadvantages, and source attribution; the card retains the marble's advantages.
- On single-column layouts, the marble card grid uses the full available content width instead of a fixed 330 px cap, so the card matches the image/container width.
