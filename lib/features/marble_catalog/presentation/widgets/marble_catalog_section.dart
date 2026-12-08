import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import '../cubit/marble_catalog_cubit.dart';
import '../cubit/marble_catalog_state.dart';
import '../../domain/entities/marble_item.dart';

class MarbleCatalogSection extends StatelessWidget { const MarbleCatalogSection({super.key});
  @override Widget build(BuildContext context) {
    final cubit = context.read<MarbleCatalogCubit>();
    return Container(color: context.palette.background, padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)), child: PageWidth(child: Directionality(textDirection: TextDirection.rtl, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading(number: '٠٧', label: 'كتالوج الخامات', title: 'اختار الرخام المناسب'),
      const SizedBox(height: 12), Text('اكتشف أنواع الرخام ومميزاتها والأسعار المنشورة.', style: AppText.body(14, color: context.palette.muted)),
      const SizedBox(height: 24),
      BlocBuilder<MarbleCatalogCubit, MarbleCatalogState>(builder: (context, state) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, children: [for (final entry in [(MarbleOrigin.all, 'الكل'), (MarbleOrigin.local, 'محلي'), (MarbleOrigin.imported, 'مستورد')]) ChoiceChip(label: Text(entry.$2), selected: state.origin == entry.$1, onSelected: (_) => cubit.setOrigin(entry.$1))]),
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
        if (state.items.isNotEmpty) LayoutBuilder(builder: (context, box) { final cols = box.maxWidth > 1050 ? 3 : box.maxWidth > 650 ? 2 : 1; final grid = GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: state.items.length, gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: cols == 1 ? 0.98 : 0.74), itemBuilder: (_, i) => _MarbleCard(item: state.items[i])); return Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: cols == 1 ? 330 : 1000), child: grid)); }),
      ])),
    ]))));
  }
}

class _MarbleCard extends StatelessWidget { const _MarbleCard({required this.item}); final MarbleItem item;
  String get price { if (item.priceMin == 0 || item.priceMax == 0) return 'لا يوجد سعر مستقر'; if (!item.hasPrice || (item.priceMin == null && item.priceMax == null)) return 'السعر مش منشور'; final p = item.priceMin != null && item.priceMax != null ? '${item.priceMin} – ${item.priceMax}' : '${item.priceMin ?? item.priceMax}'; return '$p ${item.unit}'; }
  @override Widget build(BuildContext context) => Material(color: context.palette.surface, borderRadius: BorderRadius.circular(13), clipBehavior: Clip.antiAlias, child: InkWell(onTap: () => _details(context), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Expanded(flex: 7, child: Container(color: context.palette.soft.withValues(alpha: .22), child: Stack(fit: StackFit.expand, children: [if (item.imageUrl != null && item.imageUrl!.isNotEmpty) Image.network(item.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder(context)) else _placeholder(context), Positioned(top: 10, right: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: context.palette.panel, borderRadius: BorderRadius.circular(20)), child: Text(item.origin == 'local' ? 'محلي' : 'مستورد', style: AppText.body(10, color: context.palette.onPanel))))]))),
    Expanded(flex: 5, child: Padding(padding: const EdgeInsets.fromLTRB(11, 10, 11, 9), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.nameAr, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(18, color: context.palette.textPrimary)), const SizedBox(height: 3), Text(price, style: AppText.body(13, color: context.palette.brass, weight: FontWeight.w600)), const SizedBox(height: 6), Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: _prosCons(context, 'المميزات', item.pros.take(2).toList())), const SizedBox(width: 8), Expanded(child: _prosCons(context, 'العيوب', item.cons.take(2).toList()))])), Align(alignment: AlignmentDirectional.centerStart, child: Text('التفاصيل ←', style: AppText.body(11, color: context.palette.muted)))])))
  ])));
  Widget _prosCons(BuildContext context, String title, List<String> values) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppText.body(11, color: context.palette.textSecondary, weight: FontWeight.w600)), for (final v in values) Text('• $v', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(10, color: context.palette.muted))]);
  Widget _placeholder(BuildContext context) => Container(color: context.palette.soft.withValues(alpha: .3), alignment: Alignment.center, child: Icon(Icons.diamond_outlined, size: 42, color: context.palette.muted));
  void _details(BuildContext context) => showDialog<void>(context: context, builder: (ctx) => Dialog(backgroundColor: ctx.palette.surface, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650, maxHeight: 720), child: Directionality(textDirection: TextDirection.rtl, child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Text(item.nameAr, style: AppText.display(25, color: ctx.palette.textPrimary))), IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close))]),
    if (item.imageUrl != null) ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(item.imageUrl!, height: 320, width: double.infinity, fit: BoxFit.contain, errorBuilder: (_, __, ___) => _placeholder(ctx))),
    if (item.imageLicense != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text('حقوق الصورة: ${item.sourceName ?? 'المصدر الأصلي'}${item.imageSourceUrl == null ? '' : ' • ${item.imageSourceUrl}'} • الترخيص: ${item.imageLicense}', style: AppText.body(11, color: ctx.palette.muted))),
    const SizedBox(height: 14), Text(price, style: AppText.body(15, color: ctx.palette.brass, weight: FontWeight.w600)),
    if (item.thicknessCm != null || item.finish != null) Text([if (item.thicknessCm != null) 'السُمك: ${item.thicknessCm} سم', if (item.finish != null) 'التشطيب: ${item.finish}'].join(' • '), style: AppText.body(12, color: ctx.palette.muted)),
    const SizedBox(height: 16), _detailList(ctx, 'المميزات', item.pros), const SizedBox(height: 12), _detailList(ctx, 'العيوب', item.cons),
    if (item.sourceName != null || item.priceDate != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text('المصدر: ${item.sourceName ?? 'غير محدد'}${item.priceDate == null ? '' : ' • تاريخ السعر: ${item.priceDate}'}', style: AppText.body(12, color: ctx.palette.muted))),
    if (item.note?.isNotEmpty == true) Padding(padding: const EdgeInsets.only(top: 10), child: Text(item.note!, style: AppText.body(13, color: ctx.palette.textSecondary))),
    if (item.sourceUrl != null) Padding(padding: const EdgeInsets.only(top: 8), child: SelectableText(item.sourceUrl!, style: AppText.body(11, color: ctx.palette.muted)))
  ]))))));
  Widget _detailList(BuildContext context, String title, List<String> values) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppText.display(19, color: context.palette.textPrimary)), const SizedBox(height: 7), for (final value in values) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $value', style: AppText.body(13, color: context.palette.textSecondary)))]);
}