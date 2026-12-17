import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/content/domain/entities/service_item.dart';
import 'package:osama_marble/features/content/presentation/cubit/content_cubit.dart';
import 'package:osama_marble/features/content/presentation/state/content_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_photo.dart';

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ContentCubit, ContentState>(
        builder: (context, state) => ColoredBox(
          color: context.palette.background,
          child: Column(
            children: [
              _PinnedServices(items: state.content.services),
              const SizedBox(height: 30),
              PageWidth(child: _ScopeStrip(items: state.content.scope)),
            ],
          ),
        ),
      );
}

/// A pinned viewport driven by the page's existing scroll notifier.
/// It adds no controller, animation ticker, package, or extra network source.
class _PinnedServices extends StatefulWidget {
  const _PinnedServices({required this.items});

  final List<ServiceItem> items;

  @override
  State<_PinnedServices> createState() => _PinnedServicesState();
}

class _PinnedServicesState extends State<_PinnedServices> {
  final GlobalKey _sectionKey = GlobalKey();
  ValueNotifier<double>? _pageOffset;
  double _documentTop = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pageOffset = context
        .getInheritedWidgetOfExactType<ScrollOffsetScope>()
        ?.notifier;
    _measureSection();
  }

  void _measureSection() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final render = _sectionKey.currentContext?.findRenderObject();
      if (render is! RenderBox || !render.hasSize) return;
      final top = render.localToGlobal(Offset.zero).dy +
          (_pageOffset?.value ?? 0);
      if ((top - _documentTop).abs() > 0.5) {
        setState(() => _documentTop = top);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    if (items.isEmpty) return const SizedBox.shrink();
    if (Layout.reduceMotion(context)) {
      return _StaticServices(items: items);
    }

    final height = MediaQuery.sizeOf(context).height;
    final step = height * 1.08;
    final pinDistance = step * (items.length - 1);
    final sectionHeight = height + pinDistance;
    final offset = _pageOffset ?? const AlwaysStoppedAnimation<double>(0);

    return SizedBox(
      key: _sectionKey,
      height: sectionHeight,
      child: ValueListenableBuilder<double>(
        valueListenable: offset,
        builder: (context, pageOffset, _) {
          final local = (pageOffset - _documentTop).clamp(0.0, pinDistance);
          final progress = local / step;
          final active = progress.floor().clamp(0, items.length - 1).toInt();
          final next = math.min(active + 1, items.length - 1).toInt();
          final transition = active == items.length - 1
              ? 0.0
              : Curves.easeInOutCubic.transform(progress - active);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: local,
                left: 0,
                right: 0,
                height: height,
                child: RepaintBoundary(
                  child: _ServiceStage(
                    items: items,
                    active: active,
                    next: next,
                    transition: transition,
                    height: height,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceStage extends StatelessWidget {
  const _ServiceStage({
    required this.items,
    required this.active,
    required this.next,
    required this.transition,
    required this.height,
  });

  final List<ServiceItem> items;
  final int active;
  final int next;
  final double transition;
  final double height;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    final columns = mobile ? 3 : 6;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final slabWidth = width / columns;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              WorkPhoto(
                number: items[active].photoNumber,
                width: width,
                height: height,
                cacheWidth: mobile ? 720 : 1280,
              ),
              if (next != active && transition < 1)
                Row(
                  children: List.generate(columns, (index) {
                    final direction = index.isEven ? -1.0 : 1.0;
                    final verticalOffset =
                        direction * height * (1 - transition);
                    return Expanded(
                      child: ClipRect(
                        child: SizedBox.expand(
                          child: OverflowBox(
                            alignment: Alignment.centerLeft,
                            minWidth: width,
                            maxWidth: width,
                            child: Transform.translate(
                              offset: Offset(
                                -index * slabWidth,
                                verticalOffset,
                              ),
                              child: SizedBox(
                                width: width,
                                height: height,
                                child: WorkPhoto(
                                  number: items[next].photoNumber,
                                  width: width,
                                  height: height,
                                  cacheWidth: mobile ? 720 : 1280,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              const _StageShade(),
              Positioned(
                top: 34,
                right: Layout.horizontalPadding(context),
                left: Layout.horizontalPadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'خدماتنا',
                      style: AppText.label(color: const Color(0xFFE9D5AD)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'من الحجر إلى التسليم',
                      style: AppText.display(
                        mobile ? 25 : 32,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              for (final index in {active, next})
                if (index < items.length)
                  _ServiceCopy(
                    item: items[index],
                    index: index,
                    opacity: index == active ? 1 - transition : transition,
                    height: height,
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _StageShade extends StatelessWidget {
  const _StageShade();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x99000000),
              Color(0x08000000),
              Color(0x16000000),
              Color(0xE6000000),
            ],
            stops: [0, .28, .48, 1],
          ),
        ),
      );
}

class _ServiceCopy extends StatelessWidget {
  const _ServiceCopy({
    required this.item,
    required this.index,
    required this.opacity,
    required this.height,
  });

  final ServiceItem item;
  final int index;
  final double opacity;
  final double height;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Positioned(
      right: Layout.horizontalPadding(context),
      left: Layout.horizontalPadding(context),
      bottom: height * .075,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 34 * (1 - opacity)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  arabicNumber(index + 1),
                  style: AppText.label(color: const Color(0xFFE9D5AD)),
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.display(
                    mobile ? 36 : 72,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      mobile ? 14 : 18,
                      color: const Color(0xFFE7E3DC),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StaticServices extends StatelessWidget {
  const _StaticServices({required this.items});

  final List<ServiceItem> items;

  @override
  Widget build(BuildContext context) => PageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('خدماتنا', style: AppText.label(color: context.palette.brass)),
            const SizedBox(height: 8),
            Text(
              'من الحجر إلى التسليم',
              style: AppText.display(30, color: context.palette.textPrimary),
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(arabicNumber(i + 1),
                              style: AppText.label(
                                  color: context.palette.brass)),
                          Text(items[i].title,
                              style: AppText.display(
                                  24, color: context.palette.textPrimary)),
                          Text(items[i].description,
                              style: AppText.body(
                                  14, color: context.palette.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 104,
                      height: 88,
                      child: WorkPhoto(
                        number: items[i].photoNumber,
                        cacheWidth: 320,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}

class _ScopeStrip extends StatelessWidget {
  const _ScopeStrip({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نعمل في كل عناصر المكان',
            style: AppText.label(color: context.palette.muted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items) _ScopeChip(label: item),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: context.palette.hairline),
        ),
        child: Text(
          label,
          style: AppText.body(13, color: context.palette.textSecondary),
        ),
      );
}
