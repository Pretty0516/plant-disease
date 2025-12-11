import 'package:flutter/material.dart';

class PlantCategoriesScreen extends StatelessWidget {
  const PlantCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = const [
      'Tomato',
      'Potato',
      'Cucumber',
      'Wheat',
      'Maize',
      'Apple',
      'Grape',
    ];
    final crossAxis = MediaQuery.of(context).size.width < 600 ? 2 : 4;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxis, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 3),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final c = categories[i];
          return Card(
            child: Center(child: Text(c, style: Theme.of(context).textTheme.titleMedium)),
          );
        },
      ),
    );
  }
}
