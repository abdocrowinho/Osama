import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/intro/intro_section.dart';
import 'package:osama_marble/core/widgets/action_button.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';
import 'package:osama_marble/features/shell/presentation/widgets/theme_toggle.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ShellCubit, ShellState>(
        builder: (context, state) {
          final color = context.palette.textPrimary;
          final offset = ScrollOffsetScope.of(context);
          final viewportHeight = MediaQuery.sizeOf(context).height;
          final maxIntroOffset = IntroSection.trackHeight(context) - viewportHeight;
          final progress = offset <= maxIntroOffset && maxIntroOffset > 0
              ? (offset / maxIntroOffset).clamp(0.0, 1.0).toDouble()
              : 0.0;
          return Container(
            height: 72,
            decoration: BoxDecoration(
              color: context.palette.surface,
              border: Border(
                bottom: BorderSide(color: context.palette.hairline),
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Layout.horizontalPadding(context),
                    ),
                    child: Row(
                      children: [
                        _Logo(color: color),
                        const Spacer(),
                        if (Layout.isMobile(context))
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const ThemeToggle(onDark: false),
                              _MenuButton(color: color, open: state.isMenuOpen),
                            ],
                          )
                        else
                          _Links(color: color),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  width: MediaQuery.sizeOf(context).width * progress,
                  height: 3,
                  child: const ColoredBox(color: Color(0xFFC9A96A)),
                ),
              ],
            ),
          );
        },
      );
}

class _Logo extends StatelessWidget {
  const _Logo({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => context
            .read<ShellCubit>()
            .onIntent(const SectionRequested(SiteSection.home)),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 2,
                color: context.palette.brass,
              ),
              const SizedBox(width: 10),
              Text('أسامة غريب', style: AppText.display(25, color: color)),
            ],
          ),
        ),
      );
}

class _Links extends StatelessWidget {
  const _Links({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShellCubit>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final section in SiteSection.navigation)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 22),
            child: _NavLink(
              label: section.title,
              color: color,
              onTap: () => cubit.onIntent(SectionRequested(section)),
            ),
          ),
        const SizedBox(width: 14),
        const ThemeToggle(onDark: false),
        const SizedBox(width: 12),
        ActionButton(
          label: 'اطلب معاينة',
          style: ActionButtonStyle.outlineDark,
          onTap: () =>
              cubit.onIntent(const SectionRequested(SiteSection.contact)),
        ),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 150),
              style: AppText.body(
                13,
                color: _hovered ? context.palette.brass : widget.color,
                weight: _hovered ? FontWeight.w500 : FontWeight.w400,
              ),
              child: Text(widget.label),
            ),
          ),
        ),
      );
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.color, required this.open});
  final Color color;
  final bool open;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => context.read<ShellCubit>().onIntent(const MenuToggled()),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            open ? 'إغلاق' : 'القائمة',
            style: AppText.body(14, color: color, weight: FontWeight.w500),
          ),
        ),
      );
}
