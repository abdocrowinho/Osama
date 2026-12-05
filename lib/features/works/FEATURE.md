# works

Gallery of finished-work photos plus a short showcase video, and a full-screen lightbox.

- Intent: `WorksStarted`, `WorkOpened`, `WorkClosed`, `WorkStepped`
- State: `WorksState` (works, rows, selectedIndex)
- Use cases: `GetWorks`, `BuildWorkRows` (groups photos into editorial rows by aspect ratio), `StepWorkSelection` (wraps around)
- Data: `works_repository_impl.dart` holds titles and real aspect ratios. Titles only describe what is visible.
- Wide screens: rows where flex follows aspect ratio, so photos in a row share one height and nothing is cropped. Phones: one column.
