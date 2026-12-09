// Full-screen viewer. Esc closes; arrow keys step (left = next in RTL).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';

class Lightbox extends StatelessWidget {
  const Lightbox({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WorksCubit, WorksState>(builder: (context, state) {
        final item = state.selected;
        if (item == null) return const SizedBox.shrink();
        return _LightboxBody(item: item);
      });
}

class _LightboxBody extends StatelessWidget {
  const _LightboxBody({required this.item});
  final WorkItem item;

  KeyEventResult _onKey(BuildContext context, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final cubit = context.read<WorksCubit>();
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) cubit.onIntent(const WorkClosed());
    if (key == LogicalKeyboardKey.arrowLeft) {
      cubit.onIntent(const WorkStepped(-1));
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      cubit.onIntent(const WorkStepped(1));
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WorksCubit>();
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) => _onKey(context, event),
      child: GestureDetector(
        onTap: () => cubit.onIntent(const WorkClosed()),
        child: Container(
          color: const Color(0xF2111110),
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
          child: Stack(children: [
            // The whole photo, at its own proportions, inside the viewport.
            Positioned.fill(
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? Image.network(
                      item.imageUrl!,
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                    )
                  : Image.asset(
                      Assets.work(item.number),
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                    ),
            ),
            Positioned(
              top: -52,
              right: 0,
              left: 0,
              child: _TopBar(title: item.title),
            ),
            _Arrow(
              alignment: Alignment.centerLeft,
              icon: Icons.chevron_left_rounded,
              tooltip: 'اللي قبله',
              onTap: () => cubit.onIntent(const WorkStepped(-1)),
            ),
            _Arrow(
              alignment: Alignment.centerRight,
              icon: Icons.chevron_right_rounded,
              tooltip: 'اللي بعده',
              onTap: () => cubit.onIntent(const WorkStepped(1)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final Alignment alignment;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignment,
        child: Tooltip(
          message: tooltip,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x66000000),
              ),
              child: Icon(
                icon,
                size: 30,
                color: AppColors.textLight,
                textDirection: TextDirection.ltr,
              ),
            ),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WorksCubit>();
    Widget action(String label, VoidCallback onTap) => GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(label,
                style: AppText.body(15,
                    color: AppColors.textLight, weight: FontWeight.w500)),
          ),
        );
    return Row(children: [
      Expanded(
          child: Text(title,
              style: AppText.display(24, color: AppColors.textLight))),
      action('السابق', () => cubit.onIntent(const WorkStepped(-1))),
      action('التالي', () => cubit.onIntent(const WorkStepped(1))),
      action('إغلاق', () => cubit.onIntent(const WorkClosed())),
    ]);
  }
}
