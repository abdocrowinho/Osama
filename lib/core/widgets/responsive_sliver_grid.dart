import 'package:flutter/material.dart';
import 'package:osama_marble/core/responsive/layout.dart';

class ResponsiveSliverGrid<T> extends StatelessWidget {
  const ResponsiveSliverGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.childAspectRatio = 0.82,
    this.crossAxisSpacing = 18,
    this.mainAxisSpacing = 22,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;

  int _columns(double width) {
    if (width >= Layout.desktopGridBreakpoint) return 4;
    if (width >= Layout.mobileBreakpoint) return 3;
    if (width >= Layout.largePhoneBreakpoint) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = _columns(constraints.crossAxisExtent);
          return SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => RepaintBoundary(
                child: itemBuilder(context, items[index], index),
              ),
              childCount: items.length,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: crossAxisSpacing,
              mainAxisSpacing: mainAxisSpacing,
              childAspectRatio: childAspectRatio,
            ),
          );
        },
      );
}
