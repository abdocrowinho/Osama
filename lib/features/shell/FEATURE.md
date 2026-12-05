# shell

Page frame: fixed navigation bar, phone menu, footer, and `SitePage` which stacks all sections and owns the scroll controller.

MVI flow
- Intent: `ScrollOffsetChanged`, `SectionRequested`, `MenuToggled` (`intent/shell_intent.dart`)
- State: `ShellState` (is the page scrolled, is the phone menu open)
- Event: `ScrollToSection` (one-shot, handled in `SitePage` with `Scrollable.ensureVisible`)
- Cubit: `ShellCubit` extends `MviCubit`. No data work, only turns intents into state and events.

UI: `pages/site_page.dart`, `widgets/nav_bar.dart`, `mobile_menu.dart`, `site_footer.dart`.
