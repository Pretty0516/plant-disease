import 'package:flutter/material.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  // Public accessor for catalog reuse
  static List<Map<String, String>> catalog() => _products;

  @override
  Widget build(BuildContext context) {
    final products = _products;
    return Scaffold(
      appBar: AppBar(title: const Text('Disease product')),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.9, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemCount: products.length,
        itemBuilder: (_, i) {
          final p = products[i];
          return _ProductTile(product: p);
        },
      ),
    );
  }

  static const List<Map<String, String>> _products = [
    {'name': 'Copper Fungicide', 'ml': '100 ml', 'asset': 'images/copper_fungicide.jpg', 'disease': 'Blight', 'method': 'Spray diluted solution evenly on leaves.'},
    {'name': 'Neem Oil', 'ml': '250 ml', 'asset': 'images/neem_oil.jpg', 'disease': 'Powdery mildew', 'method': 'Mix with water and apply weekly.'},
    {'name': 'Sulfur Dust', 'ml': '500 g', 'asset': 'images/sulfur_dust.jpg', 'disease': 'Rust', 'method': 'Dust lightly over affected areas.'},
    {'name': 'Bordeaux Mixture', 'ml': '500 ml', 'asset': 'images/bordeaux_mixture.jpg', 'disease': 'Downy mildew', 'method': 'Apply as protective spray.'},
    {'name': 'Baking Soda Spray', 'ml': '300 ml', 'asset': 'images/baking_soda_spray.jpg', 'disease': 'Powdery mildew', 'method': 'Mix and spray on leaves.'},
    {'name': 'Hydrogen Peroxide', 'ml': '200 ml', 'asset': 'images/hydrogen_peroxide.png', 'disease': 'Root rot', 'method': 'Water soil with diluted solution.'},
    {'name': 'Potassium Bicarbonate', 'ml': '100 ml', 'asset': 'images/potassium_bicarbonate.jpg', 'disease': 'Fungal spots', 'method': 'Spray weekly.'},
    {'name': 'Chlorothalonil', 'ml': '250 ml', 'asset': 'images/chlorothalonil.jpg', 'disease': 'Leaf spot', 'method': 'Apply per label.'},
    {'name': 'Mancozeb', 'ml': '200 ml', 'asset': 'images/mancozeb.jpg', 'disease': 'Anthracnose', 'method': 'Spray preventative.'},
    {'name': 'Captan', 'ml': '150 ml', 'asset': 'images/captan.png', 'disease': 'Scab', 'method': 'Apply after rain.'},
    {'name': 'Trichoderma', 'ml': '100 g', 'asset': 'images/trochoderma.jpg', 'disease': 'Fusarium wilt', 'method': 'Soil drench.'},
    {'name': 'Streptomycin', 'ml': '100 ml', 'asset': 'images/streptomycin.jpg', 'disease': 'Bacterial leaf spot', 'method': 'Apply per label.'},
    {'name': 'Copper Hydroxide', 'ml': '200 ml', 'asset': 'images/copper_hydroxide.jpg', 'disease': 'Bacterial blight', 'method': 'Spray evenly.'},
    {'name': 'Azoxystrobin', 'ml': '120 ml', 'asset': 'images/azoxystrobin.jpg', 'disease': 'Fungal rot', 'method': 'Follow label.'},
    {'name': 'Myclobutanil', 'ml': '150 ml', 'asset': 'images/myclobutanil.jpg', 'disease': 'Powdery mildew', 'method': 'Apply as directed.'},
    {'name': 'Propiconazole', 'ml': '100 ml', 'asset': 'images/propiconazole.jpg', 'disease': 'Rust', 'method': 'Spray affected areas.'},
    {'name': 'Tebuconazole', 'ml': '100 ml', 'asset': 'images/tebuconazole.jpg', 'disease': 'Leaf spot', 'method': 'Preventive spray.'},
    {'name': 'Sulfur Wettable', 'ml': '400 g', 'asset': 'images/sulfur_wettable.jpg', 'disease': 'Mildew', 'method': 'Mix and spray.'},
  ];
}

class _ProductTile extends StatelessWidget {
  final Map<String, String> product;
  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final name = product['name']!;
    final ml = product['ml']!;
    final asset = product['asset']!;
    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(name),
            content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 150, child: Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 48))),
              const SizedBox(height: 8),
              Text('Size: $ml'),
              Text('Cures: ${product['disease'] ?? '-'}'),
              const SizedBox(height: 8),
              const Text('Method', style: TextStyle(fontWeight: FontWeight.w600)),
              Text(product['method'] ?? '-'),
            ]),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2))]),
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Center(child: Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.medical_services, color: Colors.green))))
          ,
          const SizedBox(height: 8),
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(ml, style: const TextStyle(color: Colors.black54)),
        ]),
      ),
    );
  }
}
