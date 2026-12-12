# Behind the scenes

The home preview shows a fixed subset controlled by `homePreviewItemCount`. The standalone clips page uses the shared pinned `SiteScaffold` and a lazy `ResponsiveSliverGrid`.

Clip playback remains in the existing `ClipPolaroid` and `ClipOverlay` widgets. The full page opens the same overlay flow and does not use the home scroll scope when it closes.
