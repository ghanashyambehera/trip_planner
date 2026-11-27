import 'package:flutter/material.dart';
import 'package:trip_planner/domain/entities/city.dart';

class CitySelector extends StatelessWidget {
  const CitySelector({
    super.key,
    required this.label,
    required this.value,
    required this.cities,
    required this.onSelected,
  });

  final String label;
  final String? value;
  final List<City> cities;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      key: ValueKey('$label-$value-${cities.length}'),
      initialValue: TextEditingValue(text: value ?? ''),
      displayStringForOption: (option) => option,
      optionsBuilder: (textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        if (query.isEmpty) {
          return cities.map((city) => city.name);
        }
        return cities
            .map((city) => city.name)
            .where((name) => name.toLowerCase().contains(query));
      },
      onSelected: onSelected,
      fieldViewBuilder: (
        context,
        controller,
        focusNode,
        onFieldSubmitted,
      ) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            hintText: 'Type or pick a city',
            prefixIcon: const Icon(Icons.place_outlined),
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (text) {
            final needle = text.trim().toLowerCase();
            for (final city in cities) {
              if (city.name.toLowerCase() == needle) {
                onSelected(city.name);
                return;
              }
            }
          },
        );
      },
    );
  }
}
