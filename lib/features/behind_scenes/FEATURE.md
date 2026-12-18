# Behind the scenes

The home preview shows a fixed subset controlled by `homePreviewItemCount`. The standalone clips page uses the shared pinned `SiteScaffold` and a lazy `ResponsiveSliverGrid`.

Standalone clip cards use the shared core `MediaGridCard`; tapping a card opens the existing `ClipOverlay`. The full page opens the same overlay flow and does not use the home scroll scope when it closes.

- The standalone grid uses the same 0.82 aspect ratio as the works grid and shows a centered play icon on every clip card.
- The full-screen clip overlay includes play/pause, elapsed and total time, and a seek slider.
- Grouped clips are returned as one API item. Flutter requests the first part only when playback starts, preloads only the next part near the end, and resolves seeks through the group-part endpoint.
- Individual clips continue to initialize only after a clip is opened.

## API integration

- Requests use the shared injected `WebServices` client.
- Clip names come only from the API response field `title_ar`; Flutter has no local group mapping or title map.
- Group posters, order, and total duration are provided by Supabase. The API does not send part video URLs in the list response.
