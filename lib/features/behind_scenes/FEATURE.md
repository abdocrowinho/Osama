# Behind the scenes

The home preview shows a fixed subset controlled by `homePreviewItemCount`. The standalone clips page uses the shared pinned `SiteScaffold` and a lazy `ResponsiveSliverGrid`.

Standalone clip cards use the shared core `MediaGridCard`; tapping a card opens the existing `ClipOverlay`. The full page opens the same overlay flow and does not use the home scroll scope when it closes.

- The standalone grid uses the same 0.82 aspect ratio as the works grid and shows a centered play icon on every clip card.
- The full-screen clip overlay includes play/pause, elapsed and total time, and a seek slider. Video data is still initialized only after a clip is opened.
- Home Behind the Scenes cards and their existing inline playback behavior are unchanged.

## API integration

- Requests use the shared injected `WebServices` client. Repository instances are registered centrally and reused by home and standalone views; feature widgets no longer create or close HTTP clients.
- Clip names come only from the API response field `title_ar`; Flutter contains no per-video title map or locally assigned group titles. When the API title is empty, the UI falls back to the clip number.
