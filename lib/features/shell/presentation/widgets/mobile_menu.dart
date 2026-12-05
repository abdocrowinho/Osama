// Full-screen list of links for phones.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/widgets/theme_toggle.dart';

class MobileMenu extends StatelessWidget {
  const MobileMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShellCubit>();
    return Container(
      color: context.palette.background,
      padding: const EdgeInsets.fromLTRB(24, 120, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final section in SiteSection.navigation)
            GestureDetector(
              onTap: () => cubit.onIntent(SectionRequested(section)),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: context.palette.hairline)),
                ),
                child: Text(section.title, style: AppText.display(34)),
              ),
            ),
          const SizedBox(height: 28),
          const ThemeToggle(onDark: false, showLabel: true),
        ],
      ),
    );
  }
}
