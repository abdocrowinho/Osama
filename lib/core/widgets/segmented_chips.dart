import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';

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
            selectedColor: palette.soft,
            labelStyle: TextStyle(
              color: selectedValue == item.value
                  ? palette.textPrimary
                  : palette.textSecondary,
            ),
          ),
      ],
    );
  }
}
