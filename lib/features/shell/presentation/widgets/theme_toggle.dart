// A small sun/moon switch. Quiet, one hairline, no app-like pill.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, required this.onDark, this.showLabel = false});

  final bool onDark;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = onDark ? palette.onPanel : palette.textPrimary;
    return BlocBuilder<ShellCubit, ShellState>(
      buildWhen: (a, b) => a.isDarkTheme != b.isDarkTheme,
      builder: (context, state) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.read<ShellCubit>().onIntent(const ThemeToggled()),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                child: Icon(
                  state.isDarkTheme
                      ? Icons.nightlight_round
                      : Icons.wb_sunny_outlined,
                  key: ValueKey(state.isDarkTheme),
                  size: 18,
                  color: color,
                ),
              ),
              if (showLabel) ...[
                const SizedBox(width: 10),
                Text(
                  state.isDarkTheme ? 'نهاري' : 'ليلي',
                  style: TextStyle(
                    fontFamily: 'ReemKufi',
                    fontSize: 15,
                    height: 1.4,
                    color: color,
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
