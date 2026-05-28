import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class FilterOption {
  const FilterOption({required this.value, required this.label});

  final String value;
  final String label;
}

class FilterSheet extends StatelessWidget {
  const FilterSheet({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<FilterOption> options;
  final String? selectedValue;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children:
          options.map((option) {
            final isSelected = selectedValue == option.value;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                option.label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing:
                  isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
              onTap: () {
                onSelected(option.value);
                Navigator.of(context).pop();
              },
            );
          }).toList(),
    );
  }
}
