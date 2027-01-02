import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';

class SegmentedChipItem<T> {
  const SegmentedChipItem({required this.label, required this.value});

  final String label;
  final T value;
}

class SegmentedChips<T> extends StatelessWidget {
  const SegmentedChips({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onSelected,
    this.spacing = 8,
  });

  final List<SegmentedChipItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onSelected;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Wrap(
      spacing: spacing,
      children: [
        for (final item in items)
          ChoiceChip(
            label: Text(item.label),
            selected: selectedValue == item.value,
            onSelected: (_) => onSelected(item.value),
            selectedColor: palette.brass,
            backgroundColor: palette.surface,
            showCheckmark: false,
            shape: const StadiumBorder(),
            side: BorderSide(
              color: selectedValue == item.value ? palette.brass : palette.hairline,
            ),
            labelStyle: AppText.body(
              13,
              color: selectedValue == item.value
                  ? palette.background
                  : palette.textSecondary,
            ),
          ),
      ],
    );
  }
}
