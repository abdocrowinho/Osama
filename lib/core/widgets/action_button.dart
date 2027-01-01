import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';

enum ActionButtonStyle { solidLight, outlineLight, solidDark, outlineDark, outlineIntro }

class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.style = ActionButtonStyle.solidDark,
  });

  final String label;
  final VoidCallback onTap;
  final ActionButtonStyle style;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _hovered = false;

  bool get _onDarkBackground =>
      widget.style == ActionButtonStyle.solidLight ||
      widget.style == ActionButtonStyle.outlineLight ||
      widget.style == ActionButtonStyle.outlineIntro;

  bool get _solid =>
      widget.style == ActionButtonStyle.solidLight ||
      widget.style == ActionButtonStyle.solidDark;

  Color _baseColor(AppPalette palette) =>
      widget.style == ActionButtonStyle.outlineIntro
          ? AppColors.textLight
          : (_onDarkBackground ? palette.onPanel : palette.textPrimary);

  Color _background(AppPalette palette) {
    if (_solid) {
      return _hovered
          ? (_onDarkBackground ? palette.soft : palette.brass)
          : _baseColor(palette);
    }
    return _hovered
        ? (widget.style == ActionButtonStyle.outlineIntro
            ? AppColors.textLight.withValues(alpha: 0.12)
            : palette.brass.withValues(alpha: 0.08))
        : Colors.transparent;
  }

  Color _foreground(AppPalette palette) {
    if (!_solid) {
      return widget.style == ActionButtonStyle.outlineIntro
          ? AppColors.textLight
          : palette.brass;
    }
    if (_hovered) {
      return _onDarkBackground ? palette.panel : palette.onPanel;
    }
    return _onDarkBackground ? palette.panel : palette.surface;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final base = _baseColor(palette);
    final foreground = _foreground(palette);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          decoration: BoxDecoration(
            color: _background(palette),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: _solid
                  ? (_hovered ? palette.brass : base)
                  : (widget.style == ActionButtonStyle.outlineIntro
                      ? AppColors.textLight
                      : palette.brass),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: AppText.body(
                  14,
                  color: foreground,
                  weight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.arrow_outward_rounded,
                size: 15,
                color: _solid
                    ? foreground
                    : (widget.style == ActionButtonStyle.outlineIntro
                        ? AppColors.textLight
                        : palette.brass),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
