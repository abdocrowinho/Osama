// Actions the navigation and page can send.
import 'package:osama_marble/core/model/site_section.dart';

sealed class ShellIntent {
  const ShellIntent();
}

class ScrollOffsetChanged extends ShellIntent {
  const ScrollOffsetChanged(this.offset);
  final double offset;
}

class SectionRequested extends ShellIntent {
  const SectionRequested(this.section);
  final SiteSection section;
}

class MenuToggled extends ShellIntent {
  const MenuToggled();
}

class ThemeToggled extends ShellIntent {
  const ThemeToggled();
}
