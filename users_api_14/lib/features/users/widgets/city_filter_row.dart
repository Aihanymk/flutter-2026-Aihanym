import 'package:flutter/material.dart';

/// "All" + one chip per city. The choice is stored by SettingsModel.
class CityFilterRow extends StatelessWidget {
  const CityFilterRow({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelected,
  });

  final List<String> cities;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          for (final city in <String?>[null, ...cities])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(city ?? 'All'),
                selected: selected == city,
                onSelected: (_) => onSelected(city),
              ),
            ),
        ],
      ),
    );
  }
}
