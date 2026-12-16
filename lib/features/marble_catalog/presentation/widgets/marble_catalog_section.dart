import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/home_preview.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/core/widgets/segmented_chips.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:osama_marble/features/contact/data/repositories/contact_repository_impl.dart';
import '../cubit/marble_catalog_cubit.dart';
import '../cubit/marble_catalog_state.dart';
import '../../domain/entities/marble_item.dart';
import 'package:osama_marble/features/marble_catalog/presentation/pages/marble_catalog_full_page.dart';
import 'marble_catalog_card.dart';

class MarbleCatalogSection extends StatelessWidget {
  const MarbleCatalogSection({super.key, this.fullPage = false});
  final bool fullPage;
  static Future<void> inquire(MarbleItem item) async { final uri = _inquiryUri(item); if (uri == null) return; try { await launchUrl(uri, webOnlyWindowName: '_blank'); } catch (_) {} }
  static Uri? _inquiryUri(MarbleItem item) { final digits = (const ContactRepositoryImpl().load().whatsapp ?? '').replaceAll(RegExp(r'[^0-9]'), ''); if (digits.isEmpty) return null; return Uri.https('wa.me', '/$digits', {'text': _inquiryMessage(item)}); }
  static String _inquiryMessage(MarbleItem item) => 'السلام عليكم، عايز أستفسر عن رخام ${item.nameAr}. متوفر عندكم؟';
  @override Widget build(BuildContext context) {
    final cubit = context.read<MarbleCatalogCubit>();
    return Container(color: context.palette.background, padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)), child: PageWidth(child: Directionality(textDirection: TextDirection.rtl, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(number: '٠٧', label: 'كتالوج الخامات', title: 'اختار الرخام المناسب'),
      const SizedBox(height: 12), Text('اكتشف أنواع الرخام ومميزاتها.', style: AppText.body(14, color: context.palette.muted)),
      const SizedBox(height: 24),
      BlocBuilder<MarbleCatalogCubit, MarbleCatalogState>(builder: (context, state) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SegmentedChips<MarbleOrigin>(
          items: const [
            SegmentedChipItem(label: 'الكل', value: MarbleOrigin.all),
            SegmentedChipItem(label: 'محلي', value: MarbleOrigin.local),
            SegmentedChipItem(label: 'مستورد', value: MarbleOrigin.imported),
          ],
          selectedValue: state.origin,
          onSelected: cubit.setOrigin,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, box) => Center(child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth > 650 ? 1000 : 330),
          child: TextField(textDirection: TextDirection.rtl, onChanged: cubit.setQuery, decoration: InputDecoration(hintText: 'ابحث باسم الرخام...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: context.palette.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
        ))),
        const SizedBox(height: 20),
        if (state.offline && state.updatedAt != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text('بيانات محفوظة دون اتصال • آخر تحديث: ${state.updatedAt}', style: AppText.body(11, color: context.palette.muted))),
        if (state.error != null) Padding(padding: const EdgeInsets.all(24), child: Center(child: Column(children: [Text(state.error!, style: AppText.body(14, color: context.palette.textPrimary)), TextButton(onPressed: cubit.load, child: const Text('إعادة المحاولة'))]))),
        if (state.loading && state.items.isEmpty) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        if (!state.loading && state.error == null && state.items.isEmpty) Padding(padding: const EdgeInsets.all(32), child: Center(child: Text('مفيش أنواع مطابقة.', style: AppText.body(14, color: context.palette.muted)))),
        if (state.items.isNotEmpty) _MarbleGrid(key: ValueKey('${state.origin.name}-${state.query}-${state.items.length}'), items: fullPage ? state.items : state.items.take(homePreviewItemCount).toList(), onInquire: inquire),
        if (!fullPage)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 30, 0, 12),
            child: Center(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const MarbleCatalogFullPage()),
                ),
                icon: const Icon(Icons.arrow_back, size: 17),
                label: const Text('شاهد المزيد'),
              ),
            ),
          ),
      ])),
    ]))));
  }
}

class _MarbleGrid extends StatelessWidget {
  const _MarbleGrid({
    super.key,
    required this.items,
    required this.onInquire,
  });

  final List<MarbleItem> items;
  final ValueChanged<MarbleItem> onInquire;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth =
              constraints.maxWidth < 260 ? constraints.maxWidth : 260.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (var i = 0; i < items.length; i++)
                    SizedBox(
                      width: cardWidth,
                      child: MarbleCatalogCard(
                        item: items[i],
                        onInquire: onInquire,
                        preloadImageUrls: items
                            .skip(i + 1)
                            .map((item) => item.imageUrl ?? '')
                            .where((url) => url.isNotEmpty)
                            .take(2)
                            .toList(),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
}

