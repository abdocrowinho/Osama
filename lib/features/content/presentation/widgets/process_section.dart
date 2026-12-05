// Four steps on a single hairline. Vertical on phones.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/content/domain/entities/process_step.dart';
import 'package:osama_marble/features/content/presentation/cubit/content_cubit.dart';
import 'package:osama_marble/features/content/presentation/state/content_state.dart';

class ProcessSection extends StatelessWidget {
  const ProcessSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Container(
      color: context.palette.background,
      padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
      child: PageWidth(
        child: BlocBuilder<ContentCubit, ContentState>(
          builder: (context, state) {
            final steps = state.content.steps;
            final cells = [
              for (var i = 0; i < steps.length; i++)
                Reveal(
                  delay: Duration(milliseconds: 160 * i),
                  child: _StepCell(index: i, step: steps[i]),
                ),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Reveal(
                  child: SectionHeading(
                    number: '٠٤',
                    label: 'طريقة العمل',
                    title: 'أربع خطوات واضحة',
                  ),
                ),
                const SizedBox(height: 64),
                if (mobile)
                  Column(children: cells)
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final cell in cells) Expanded(child: cell),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StepCell extends StatelessWidget {
  const _StepCell({required this.index, required this.step});
  final int index;
  final ProcessStep step;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsetsDirectional.only(top: 22, end: 28, bottom: 32),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.palette.textPrimary)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(arabicNumber(index + 1),
                style: AppText.display(54, color: context.palette.brass)),
            const SizedBox(height: 14),
            Text(step.title, style: AppText.body(18)),
          ],
        ),
      );
}
