import 'package:flutter/material.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(title),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: colors.primary,
      backgroundColor: colors.surfaceContainerLowest,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: isSelected ? colors.onPrimary : colors.onSurface,
        fontWeight: FontWeight.w600,
      ),
      shape: const StadiumBorder(),
      side: BorderSide(
        color: isSelected ? Colors.transparent : colors.outlineVariant,
      ),
    );
  }
}
