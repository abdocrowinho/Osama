import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/core/widgets/brand_mark.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/action_button.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';
import 'package:osama_marble/features/shell/presentation/widgets/theme_toggle.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key, this.onIntro = false, this.onSkipIntro});
  final bool onIntro;
  final VoidCallback? onSkipIntro;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ShellCubit, ShellState>(
        builder: (context, state) {
          final color = onIntro ? const Color(0xFFF3ECE1) : context.palette.textPrimary;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            height: 72,
            decoration: onIntro ? null : BoxDecoration(
              color: context.palette.surface,
              border: Border(bottom: BorderSide(color: context.palette.hairline)),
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
                        _Logo(color: color, onIntro: onIntro),
                        if (onIntro && onSkipIntro != null)
                          _SkipIntroButton(onTap: onSkipIntro!),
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
                          _Links(color: color, onIntro: onIntro, activeSection: state.activeSection),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _Logo extends StatelessWidget {
  const _Logo({required this.color, this.onIntro = false});
  final Color color;
  final bool onIntro;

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
              CustomPaint(
                size: const Size(29, 38),
                painter: BrandMarkPainter(
                  color: color,
                  dotColor: context.palette.isDark
                      ? AppColors.logoRedDark
                      : AppColors.logoRedLight,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'أسامة غريب',
                style: AppText.display(Layout.isMobile(context) ? 21 : 25, color: color),
              ),
            ],
          ),
        ),
      );
}

class _Links extends StatelessWidget {
  const _Links({required this.color, required this.onIntro, required this.activeSection});
  final Color color;
  final bool onIntro;
  final SiteSection activeSection;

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
              active: activeSection == section,
              onTap: () => cubit.onIntent(SectionRequested(section)),
            ),
          ),
        const SizedBox(width: 14),
        const ThemeToggle(onDark: false),
        const SizedBox(width: 12),
        ActionButton(
          label: 'اطلب معاينة',
          style: onIntro ? ActionButtonStyle.outlineIntro : ActionButtonStyle.outlineDark,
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
    required this.active,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool active;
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
                color: widget.active ? AppColors.brandColor : (_hovered ? context.palette.brass : widget.color),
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

class _SkipIntroButton extends StatelessWidget {
  const _SkipIntroButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 8, top: 10, bottom: 10),
            child: Text(
              'تخطي المقدمة',
              style: AppText.body(
                Layout.isMobile(context) ? 12 : 13,
                color: const Color(0xFFF3ECE1),
                weight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
}
