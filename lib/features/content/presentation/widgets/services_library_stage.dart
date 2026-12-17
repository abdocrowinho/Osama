import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/features/content/domain/entities/service_item.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_photo.dart';

class ServicesLibraryStage extends StatelessWidget {
  const ServicesLibraryStage({
    super.key,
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
                cacheWidth: mobile ? 960 : 1600,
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
                top: mobile ? 94 : 104,
                right: Layout.horizontalPadding(context),
                left: Layout.horizontalPadding(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '٠٢  /  خدماتنا',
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
          opacity: opacity.clamp(0.0, 1.0).toDouble(),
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

class StaticServices extends StatelessWidget {
  const StaticServices({super.key, required this.items});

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

