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
import 'package:osama_marble/features/content/presentation/widgets/services_library_stage.dart';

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
      return StaticServices(items: items);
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
          final local = (pageOffset - _documentTop).clamp(0.0, pinDistance).toDouble();
          final progress = local / step;
          final active = progress.floor().clamp(0, items.length - 1).toInt();
          final next = (active + 1).clamp(0, items.length - 1).toInt();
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
                  child: ServicesLibraryStage(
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
