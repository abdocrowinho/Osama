// One-shot page commands.
import 'package:osama_marble/core/model/site_section.dart';

sealed class ShellEvent {
  const ShellEvent();
}

class ScrollToSection extends ShellEvent {
  const ScrollToSection(this.section);
  final SiteSection section;
}
