import 'package:flutter/material.dart';

class DiseaseDetailScreen extends StatelessWidget {
  final Map<String, String> item;
  const DiseaseDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final name = item['name'] ?? '';
    final image = item['image'] ?? '';
    final definition = item['definition'] ?? '';
    final effects = item['effects'] ?? '';
    final pattern = item['pattern'] ?? '';
    final cure = item['cure'] ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: image.isNotEmpty
                  ? Image.network(
                      image,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(height: 220, width: double.infinity, color: const Color(0xFFEAEAEA), child: const Icon(Icons.image_not_supported)),
                    )
                  : Container(height: 220, width: double.infinity, color: const Color(0xFFEAEAEA), child: const Icon(Icons.image)),
            ),
            const SizedBox(height: 16),
            if (definition.isNotEmpty) ...[
              Text('Definition', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(definition),
              const SizedBox(height: 12),
            ],
            if (effects.isNotEmpty) ...[
              Text('Disease Effects', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(effects),
              const SizedBox(height: 12),
            ],
            if (pattern.isNotEmpty) ...[
              Text('Pattern', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(pattern),
              const SizedBox(height: 12),
            ],
            if (cure.isNotEmpty) ...[
              Text('How to Cure', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(cure),
            ],
          ],
        ),
      ),
    );
  }
}
