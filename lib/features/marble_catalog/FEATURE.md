# Marble catalog

The home section and standalone catalog share the catalog cubit, repository, origin filter, search, and marble card. The origin chips are rendered by the generic core `SegmentedChips<T>` widget.

The standalone catalog uses `SiteScaffold` with a wrapping card layout so each product card keeps its content-driven height. The home preview count is controlled by the shared `homePreviewItemCount` constant. Filtering remains in `MarbleCatalogCubit` and its use-case/repository flow.

- The standalone filter/search controls are wrapped in `SliverToBoxAdapter` so they mount correctly inside the catalog's sliver scroll view on desktop and mobile.

## API integration

- Requests use the shared injected `WebServices` client. Repository instances are registered centrally and reused by home and standalone views; feature widgets no longer create or close HTTP clients.

## Marble card presentation

- Catalog images use a full-card-width square viewport with `BoxFit.contain` and retain their original API URLs.
- Product cards have a maximum width of 260 px and wrap to content height; both the home preview and standalone catalog use wrapping layouts instead of fixed-height grid cells.
- The local/imported badge overlays the image at the top-right with an 8 px inset. Text content uses 14 px padding, with the details and WhatsApp inquiry actions below the advantages.
- Cards and details omit displayed prices, disadvantages, and source attribution; the card retains the marble's advantages.
- On single-column layouts, the marble card grid uses the full available content width instead of a fixed 330 px cap, so the card matches the image/container width.

## Theme

- The catalog home section inherits the alternate marble surface and Alexandria typography from the site theme.
