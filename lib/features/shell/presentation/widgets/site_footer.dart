// Footer: name, section links, a plain copyright line.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/core/widgets/brand_mark.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShellCubit>();
    return Container(
      color: context.palette.panel,
      padding: const EdgeInsets.only(top: 56, bottom: 36),
      child: PageWidth(
        child: Column(children: [
          Flex(
            direction: Layout.isMobile(context) ? Axis.vertical : Axis.horizontal,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: Layout.isMobile(context)
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            spacing: 24,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                CustomPaint(
                  size: const Size(34, 46),
                  painter: BrandMarkPainter(
                    color: context.palette.onPanel,
                    dotColor: context.palette.isDark
                        ? AppColors.logoRedDark
                        : AppColors.logoRedLight,
                  ),
                ),
                const SizedBox(width: 14),
                Text('أسامة غريب',
                    style: AppText.display(34, color: context.palette.onPanel)),
              ]),
              Wrap(spacing: 28, runSpacing: 10, children: [
                for (final section in SiteSection.navigation)
                  GestureDetector(
                    onTap: () => cubit.onIntent(SectionRequested(section)),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Text(section.title,
                          style: AppText.body(14, color: context.palette.soft)),
                    ),
                  ),
              ]),
            ],
          ),
          const SizedBox(height: 40),
          Container(height: 1, color: context.palette.hairlineOnPanel),
          const SizedBox(height: 22),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('© أسامة غريب. جميع الحقوق محفوظة.',
                style: AppText.body(13, color: context.palette.muted)),
          ),
        ]),
      ),
    );
  }
}
