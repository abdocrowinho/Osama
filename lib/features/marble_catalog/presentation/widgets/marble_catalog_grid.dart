import 'package:flutter/material.dart';
import '../../domain/entities/marble_item.dart';
import 'marble_catalog_card.dart';

/// The catalogue cards in fixed rows: four across on a wide screen, two on a
/// phone, three in between. Every row spans the whole width it is given and the
/// cards in a row share that row's height, so the filter chips and the search
/// box above sit on the same edges as the grid.
class MarbleCatalogGrid extends StatelessWidget {
  const MarbleCatalogGrid({
    super.key,
    required this.items,
    required this.onInquire,
    this.spacing = 16,
  });

  final List<MarbleItem> items;
  final ValueChanged<MarbleItem> onInquire;
  final double spacing;

  /// Four across when there is room for it, two on a phone, three between.
  static int columnsFor(double width) {
    if (width >= 900) return 4;
    if (width >= 560) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = columnsFor(constraints.maxWidth);
          final rows = (items.length + columns - 1) ~/ columns;
          return Column(
            children: [
              for (var row = 0; row < rows; row++) ...[
                if (row > 0) SizedBox(height: spacing),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var column = 0; column < columns; column++) ...[
                        if (column > 0) SizedBox(width: spacing),
                        Expanded(child: _cardAt(row * columns + column)),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      );

  Widget _cardAt(int index) {
    if (index >= items.length) return const SizedBox.shrink();
    return MarbleCatalogCard(
      item: items[index],
      onInquire: onInquire,
      preloadImageUrls: items
          .skip(index + 1)
          .map((item) => item.imageUrl ?? '')
          .where((url) => url.isNotEmpty)
          .take(2)
          .toList(),
    );
  }
}
