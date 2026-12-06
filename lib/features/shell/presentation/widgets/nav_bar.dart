// Refined fixed masthead: transparent over the hero, warm glass on scroll.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/action_button.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';
import 'package:osama_marble/features/shell/presentation/widgets/theme_toggle.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShellCubit, ShellState>(
      builder: (context, state) {
        final solid = state.isScrolled || state.isMenuOpen;
        final color = solid ? context.palette.textPrimary : AppColors.ivory;
        final bar = AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          height: 84,
          decoration: BoxDecoration(
            color: solid
                ? (context.palette.isDark
                    ? const Color(0xE6090A0A)
                    : const Color(0xF5FAF9F5))
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: solid ? context.palette.glassBorder : Colors.transparent,
              ),
            ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: Layout.horizontalPadding(context),
          ),
          child: Row(
            children: [
              _Logo(color: color),
              const Spacer(),
              if (Layout.isMobile(context))
                Row(mainAxisSize: MainAxisSize.min, children: [
                  ThemeToggle(onDark: !solid),
                  _MenuButton(color: color, open: state.isMenuOpen),
                ])
              else
                _Links(color: color, solid: solid),
            ],
          ),
        );
        if (!solid) return bar;
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: bar,
          ),
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => context.read<ShellCubit>().onIntent(
          const SectionRequested(SiteSection.home),
        ),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 26, height: 1, color: context.palette.brass),
            const SizedBox(width: 12),
            Text('أسامة غريب', style: AppText.display(29, color: color)),
          ]),
        ),
      );
}

class _Links extends StatelessWidget {
  const _Links({required this.color, required this.solid});
  final Color color;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShellCubit>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final section in SiteSection.navigation)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 27),
            child: _NavLink(
              label: section.title,
              color: color,
              onTap: () => cubit.onIntent(SectionRequested(section)),
            ),
          ),
        const SizedBox(width: 18),
        ThemeToggle(onDark: !solid),
        const SizedBox(width: 18),
        ActionButton(
          label: 'اطلب معاينة',
          style: solid
              ? ActionButtonStyle.outlineDark
              : ActionButtonStyle.outlineLight,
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
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: AppText.body(14, color: widget.color),
                  ),
                  const SizedBox(height: 7),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: _hovered ? 1 : 0),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: value,
                        child: child,
                      ),
                    ),
                    child: Container(height: 1, color: context.palette.brass),
                  ),
                ],
              ),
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
            style: AppText.body(15, color: color, weight: FontWeight.w500),
          ),
        ),
      );
}
