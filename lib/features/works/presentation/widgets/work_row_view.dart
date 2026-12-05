// One gallery row. Flex follows each photo's aspect ratio, so photos in a
// row share one height and nothing is cropped.
import 'package:flutter/material.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/features/works/domain/entities/work_row.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_tile.dart';

class WorkRowView extends StatelessWidget {
  const WorkRowView({super.key, required this.row});

  final WorkRow row;

  @override
  Widget build(BuildContext context) => Align(
        alignment: row.alignToEnd
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: row.widthFactor,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < row.items.length; i++) ...[
                if (i > 0) const SizedBox(width: 28),
                Expanded(
                  flex: (row.items[i].aspectRatio * 1000).round(),
                  child: Reveal(
                    delay: Duration(milliseconds: 120 * i),
                    child: WorkTile(item: row.items[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}
