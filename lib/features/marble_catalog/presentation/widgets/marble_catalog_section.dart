import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/home_preview.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/core/widgets/segmented_chips.dart';
import 'package:osama_marble/core/widgets/lazy_network_photo.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:osama_marble/features/contact/data/repositories/contact_repository_impl.dart';
import '../cubit/marble_catalog_cubit.dart';
import '../cubit/marble_catalog_state.dart';
import '../../domain/entities/marble_item.dart';
import 'package:osama_marble/features/marble_catalog/presentation/pages/marble_catalog_full_page.dart';

class MarbleCatalogSection extends StatelessWidget {
  const MarbleCatalogSection({super.key, this.fullPage = false});
  final bool fullPage;
  static Future<void> inquire(MarbleItem item) async { final uri = _inquiryUri(item); if (uri == null) return; try { await launchUrl(uri, webOnlyWindowName: '_blank'); } catch (_) {} }
  static Uri? _inquiryUri(MarbleItem item) { final digits = (const ContactRepositoryImpl().load().whatsapp ?? '').replaceAll(RegExp(r'[^0-9]'), ''); if (digits.isEmpty) return null; return Uri.https('wa.me', '/$digits', {'text': _inquiryMessage(item)}); }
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

class MarbleCatalogCard extends StatelessWidget {
  const MarbleCatalogCard({
    super.key,
    required this.item,
    required this.onInquire,
    this.preloadImageUrls = const [],
  });

  final MarbleItem item;
  final ValueChanged<MarbleItem> onInquire;
  final List<String> preloadImageUrls;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Material(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _details(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                      GestureDetector(
                        onTap: () => _showImage(context),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.zoomIn,
                          child: LazyNetworkPhoto(
                            key: ValueKey(item.imageUrl),
                            url: item.imageUrl!,
                            cacheWidth: 800,
                            cacheHeight: 800,
                            background: Colors.transparent,
                            fit: BoxFit.contain,
                            preloadUrls: preloadImageUrls,
                          ),
                        ),
                      )
                    else
                      _placeholder(context),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: context.palette.panel,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.origin == 'local' ? 'محلي' : 'مستورد',
                          style: AppText.body(
                            10,
                            color: context.palette.onPanel,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nameAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display(
                        19,
                        color: context.palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _prosCons(context, 'المميزات', item.pros.take(2).toList()),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => _details(context),
                          child: Text(
                            'التفاصيل ←',
                            style: AppText.body(
                              12,
                              color: context.palette.muted,
                            ),
                          ),
                        ),
                        _InquirePill(onTap: () => onInquire(item)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _prosCons(
    BuildContext context,
    String title,
    List<String> values,
  ) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.body(
              12.5,
              color: context.palette.textSecondary,
              weight: FontWeight.w600,
            ),
          ),
          for (final value in values)
            Text(
              '• $value',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(12.5, color: context.palette.muted),
            ),
        ],
      );

  Widget _placeholder(BuildContext context) => Container(
        color: context.palette.soft.withValues(alpha: .3),
        alignment: Alignment.center,
        child: Icon(
          Icons.diamond_outlined,
          size: 42,
          color: context.palette.muted,
        ),
      );

  void _showImage(BuildContext context) {
    final imageUrl = item.imageUrl;
    if (imageUrl == null || imageUrl.isEmpty) return;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .92),
      builder: (dialogContext) {
        final size = MediaQuery.sizeOf(dialogContext);
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    width: size.width,
                    height: size.height,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white.withValues(alpha: .7),
                      size: 48,
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Material(
                    color: Colors.black.withValues(alpha: .55),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      tooltip: 'إغلاق الصورة',
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _details(BuildContext context) => showDialog<void>(context: context, builder: (ctx) => Dialog(backgroundColor: ctx.palette.surface, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650, maxHeight: 720), child: Directionality(textDirection: TextDirection.rtl, child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Text(item.nameAr, style: AppText.display(25, color: ctx.palette.textPrimary))), IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close))]),
    if (item.imageUrl != null) ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(item.imageUrl!, height: 320, width: double.infinity, fit: BoxFit.contain, cacheWidth: 900, errorBuilder: (_, __, ___) => _placeholder(ctx))),
    Padding(padding: const EdgeInsets.only(top: 10), child: Align(alignment: AlignmentDirectional.centerStart, child: _InquirePill(onTap: () => onInquire(item)))),
    if (item.thicknessCm != null || item.finish != null) Text([if (item.thicknessCm != null) 'السُمك: ${item.thicknessCm} سم', if (item.finish != null) 'التشطيب: ${item.finish}'].join(' • '), style: AppText.body(12, color: ctx.palette.muted)),
    const SizedBox(height: 16), _detailList(ctx, 'المميزات', item.pros),
    if (item.note?.isNotEmpty == true) Padding(padding: const EdgeInsets.only(top: 10), child: Text(item.note!, style: AppText.body(13, color: ctx.palette.textSecondary))),
  ]))))));
  Widget _detailList(BuildContext context, String title, List<String> values) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppText.display(19, color: context.palette.textPrimary)), const SizedBox(height: 7), for (final value in values) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text('• $value', style: AppText.body(13, color: context.palette.textSecondary)))]);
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

class _InquirePill extends StatelessWidget { const _InquirePill({required this.onTap}); final VoidCallback onTap;
  @override Widget build(BuildContext context) => Material(color: context.palette.panel, borderRadius: BorderRadius.circular(999), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(999), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), child: Row(mainAxisSize: MainAxisSize.min, children: [Text('استفسر', style: AppText.body(11, color: context.palette.onPanel, weight: FontWeight.w500)), const SizedBox(width: 6), const _WhatsappGlyph(size: 13, color: Color(0xFF25D366))]))));
}

String _inquiryMessage(MarbleItem item) {
  return 'السلام عليكم، عايز أستفسر عن رخام ${item.nameAr}. متوفر عندكم؟';
}

class _WhatsappGlyph extends StatelessWidget {
  const _WhatsappGlyph({this.size = 13, this.color = const Color(0xFF25D366)});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _WhatsappGlyphPainter(color));
}

class _WhatsappGlyphPainter extends CustomPainter {
  const _WhatsappGlyphPainter(this.color);
  final Color color;
  static final Path _path = _buildPath();
  static Path _buildPath() => Path()
      ..fillType = PathFillType.evenOdd
      ..moveTo(17.472, 14.382)
      ..cubicTo(17.175, 14.233, 15.714, 13.515, 15.442, 13.415)
      ..cubicTo(15.169, 13.316, 14.971, 13.267, 14.772, 13.565)
      ..cubicTo(14.575, 13.862, 14.005, 14.531, 13.832, 14.729)
      ..cubicTo(13.659, 14.928, 13.485, 14.952, 13.188, 14.804)
      ..cubicTo(12.891, 14.654, 11.933, 14.341, 10.798, 13.329)
      ..cubicTo(9.915, 12.541, 9.318, 11.568, 9.145, 11.27)
      ..cubicTo(8.972, 10.973, 9.127, 10.812, 9.275, 10.664)
      ..cubicTo(9.409, 10.531, 9.573, 10.317, 9.721, 10.144)
      ..cubicTo(9.87, 9.97, 9.919, 9.846, 10.019, 9.647)
      ..cubicTo(10.118, 9.449, 10.069, 9.276, 9.994, 9.127)
      ..cubicTo(9.919, 8.978, 9.325, 7.515, 9.078, 6.92)
      ..cubicTo(8.836, 6.341, 8.591, 6.42, 8.409, 6.41)
      ..cubicTo(8.236, 6.402, 8.038, 6.4, 7.839, 6.4)
      ..cubicTo(7.641, 6.4, 7.319, 6.474, 7.047, 6.772)
      ..cubicTo(6.775, 7.069, 6.007, 7.788, 6.007, 9.251)
      ..cubicTo(6.007, 10.713, 7.072, 12.126, 7.22, 12.325)
      ..cubicTo(7.369, 12.523, 9.316, 15.525, 12.297, 16.812)
      ..cubicTo(13.006, 17.118, 13.559, 17.301, 13.991, 17.437)
      ..cubicTo(14.703, 17.664, 15.351, 17.632, 15.862, 17.555)
      ..cubicTo(16.433, 17.47, 17.62, 16.836, 17.868, 16.142)
      ..cubicTo(18.116, 15.448, 18.116, 14.853, 18.041, 14.729)
      ..cubicTo(17.967, 14.605, 17.769, 14.531, 17.471, 14.382)
      ..moveTo(12.05, 21.785)
      ..lineTo(12.046, 21.785)
      ..arcToPoint(Offset(7.015, 20.407), radius: Radius.elliptical(9.87, 9.87), rotation: 0, largeArc: false, clockwise: true)
      ..lineTo(6.654, 20.193)
      ..lineTo(2.913, 21.175)
      ..lineTo(3.911, 17.527)
      ..lineTo(3.676, 17.153)
      ..arcToPoint(Offset(2.166, 11.893), radius: Radius.elliptical(9.86, 9.86), rotation: 0, largeArc: false, clockwise: true)
      ..cubicTo(2.167, 6.443, 6.602, 2.009, 12.054, 2.009)
      ..cubicTo(14.694, 2.009, 17.176, 3.039, 19.042, 4.907)
      ..arcToPoint(Offset(21.935, 11.901), radius: Radius.elliptical(9.825, 9.825), rotation: 0, largeArc: false, clockwise: true)
      ..cubicTo(21.932, 17.351, 17.498, 21.785, 12.05, 21.785)
      ..moveTo(20.463, 3.488)
      ..arcToPoint(Offset(12.05, 0), radius: Radius.elliptical(11.815, 11.815), rotation: 0, largeArc: false, clockwise: false)
      ..cubicTo(5.495, 0, 0.16, 5.335, 0.157, 11.892)
      ..cubicTo(0.157, 13.988, 0.704, 16.034, 1.745, 17.837)
      ..lineTo(0.057, 24)
      ..lineTo(6.362, 22.346)
      ..arcToPoint(Offset(12.045, 23.794), radius: Radius.elliptical(11.882, 11.882), rotation: 0, largeArc: false, clockwise: false)
      ..lineTo(12.05, 23.794)
      ..cubicTo(18.604, 23.794, 23.94, 18.459, 23.943, 11.901)
      ..arcToPoint(Offset(20.463, 3.488), radius: Radius.elliptical(11.821, 11.821), rotation: 0, largeArc: false, clockwise: false)
      ..close();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(_path, Paint()..color = color..isAntiAlias = true..style = PaintingStyle.fill);
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _WhatsappGlyphPainter oldDelegate) => oldDelegate.color != color;
}
