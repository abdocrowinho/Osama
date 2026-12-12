# Behind the scenes

The home preview shows a fixed subset controlled by `homePreviewItemCount`. The standalone clips page uses the shared pinned `SiteScaffold` and a lazy `ResponsiveSliverGrid`.

Standalone clip cards use the shared core `MediaGridCard`; tapping a card opens the full-screen vertical `ClipOverlay`. The viewer behaves like a reels feed: swipe vertically between clips, autoplay only the active clip, tap the video to pause/resume, and toggle sound. The video is constrained by its intrinsic aspect ratio with `BoxFit.contain`, so it never stretches to fill the screen. Only the active clip owns a player; adjacent pages show posters. The full page opens the same viewer flow and does not use the home scroll scope when it closes.

- The standalone grid uses the same 0.82 aspect ratio as the works grid. Home Behind the Scenes cards and playback behavior are unchanged.

## API integration

- Requests use the shared injected `WebServices` client. Repository instances are registered centrally and reused by home and standalone views; feature widgets no longer create or close HTTP clients.
