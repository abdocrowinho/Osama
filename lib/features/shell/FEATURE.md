# shell

Page frame: fixed navigation bar, phone menu, footer, and `SitePage` which stacks all sections and owns the scroll controller.

MVI flow
- Intent: `ScrollOffsetChanged`, `SectionRequested`, `MenuToggled` (`intent/shell_intent.dart`)
- State: `ShellState` (is the page scrolled, is the phone menu open)
- Event: `ScrollToSection` (one-shot, handled in `SitePage` with `Scrollable.ensureVisible`)
- Cubit: `ShellCubit` extends `MviCubit`. No data work, only turns intents into state and events.

UI: `pages/site_page.dart`, `widgets/nav_bar.dart`, `mobile_menu.dart`, `site_footer.dart`.

- `activeSection` is updated by the home scroll spy and by standalone page entry; the cubit emits only when it changes.
- `SiteScaffold` owns the standalone-page navigation chrome. A different section request pops the standalone route, waits for `ModalRoute.completed`, then dispatches the home section intent. A guard prevents duplicate pop handling while the route is leaving.

- Home sections are wrapped in `MarbleBackground` with alternating light/dark palette surfaces; navigation, footer and active links use theme accent tokens.
