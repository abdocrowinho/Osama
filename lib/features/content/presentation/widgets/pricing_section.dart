// Pricing on charcoal. No numbers until real ones are supplied; the list is
// driven by data, so adding prices later needs no layout change.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/action_button.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/content/domain/entities/price_item.dart';
import 'package:osama_marble/features/content/presentation/cubit/content_cubit.dart';
import 'package:osama_marble/features/content/presentation/state/content_state.dart';

class PricingSection extends StatelessWidget {
  const PricingSection({super.key});

  @override
  Widget build(BuildContext context) => Container(
        color: context.palette.panel,
        padding:
            EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeading(
                  number: '٠٦',
                  label: 'الأسعار',
                  title: 'التكلفة على قدر الحجر',
                  dark: true,
                ),
              ),
              const SizedBox(height: 32),
              const _PriceList(),
              const SizedBox(height: 40),
              Reveal(
                delay: const Duration(milliseconds: 250),
                child: ActionButton(
                  label: 'اطلب عرض سعر',
                  style: ActionButtonStyle.solidLight,
                  onTap: () => context.read<ContactCubit>().onIntent(
                      const ChannelPressed(ContactChannel.whatsapp)),
                ),
              ),
            ],
          ),
        ),
      );
}

class _PriceList extends StatelessWidget {
  const _PriceList();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ContentCubit, ContentState>(builder: (context, state) {
        final prices = state.content.prices;
        if (prices.isEmpty) {
          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              'التكلفة بتختلف على حسب نوع الرخام والمساحة والتفاصيل المطلوبة، '
              'فبنحددها بعد ما نشوف المكان ونعرف المقاسات. ابعتلنا تفاصيل المكان '
              'ونرجّعلك بعرض سعر واضح.',
              style: AppText.body(16, color: context.palette.onPanel),
            ),
          );
        }
        return Column(children: [for (final p in prices) _PriceRow(item: p)]);
      });
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.item});
  final PriceItem item;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.palette.hairlineOnPanel)),
        ),
        child: Row(children: [
          Expanded(
              child: Text(item.title,
                  style: AppText.body(17, color: context.palette.onPanel))),
          Text(item.value, style: AppText.display(26, color: context.palette.soft)),
        ]),
      );
}
