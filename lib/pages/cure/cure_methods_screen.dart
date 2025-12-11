import 'package:flutter/material.dart';

class CureMethodsScreen extends StatelessWidget {
  const CureMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cures = const [
      {
        'disease': 'Powdery Mildew',
        'methods': 'Remove infected leaves, improve airflow, apply sulfur or potassium bicarbonate.'
      },
      {
        'disease': 'Late Blight',
        'methods': 'Use resistant varieties, remove debris, copper sprays, avoid overhead watering.'
      },
      {
        'disease': 'Leaf Spot',
        'methods': 'Sanitize tools, prune for airflow, apply chlorothalonil or neem oil.'
      },
      {
        'disease': 'Rust',
        'methods': 'Remove infected tissue, rotate crops, use fungicides like myclobutanil.'
      },
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: cures.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final item = cures[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['disease']!, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(item['methods']!),
              ],
            ),
          ),
        );
      },
    );
  }
}
