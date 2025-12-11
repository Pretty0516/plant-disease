import 'package:flutter/material.dart';
import '../profile/profile_screen.dart';
import 'disease_detail_screen.dart';

class DiseaseDictionaryScreen extends StatefulWidget {
  const DiseaseDictionaryScreen({super.key});

  @override
  State<DiseaseDictionaryScreen> createState() => _DiseaseDictionaryScreenState();
}

class _DiseaseDictionaryScreenState extends State<DiseaseDictionaryScreen> {
  String _selected = 'Apple';
  static const Map<String, List<Map<String, String>>> _catalog = {
    'Apple': [
      {'name': 'Apple Scab Leaf', 'code': 'Apple_Scab', 'img': 'images/apple_scab.jpg'},
      {'name': 'Apple rust leaf', 'code': 'Apple_Rust', 'img': 'images/apple_rust.jpg'},
    ],
    'Bell pepper': [
      {'name': 'Bell_pepper leaf spot', 'code': 'BellPepper_LeafSpot', 'img': 'images/BellPepper_LeafSpot.jpg'},
    ],
    'Corn': [
      {'name': 'Corn Gray leaf spot', 'code': 'Corn_GrayLeafSpot', 'img': 'images/Corn_GrayLeafSpot.jpg'},
      {'name': 'Corn leaf blight', 'code': 'Corn_LeafBlight', 'img': 'images/Corn_LeafBlight.jpg'},
      {'name': 'Corn rust leaf', 'code': 'Corn_Rust', 'img': 'images/Corn_Rust.jpg'},
    ],
    'Potato': [
      {'name': 'Potato leaf early blight', 'code': 'Potato_EarlyBlight', 'img': 'images/Potato_EarlyBlight.jpg'},
      {'name': 'Potato leaf late blight', 'code': 'Potato_LateBlight', 'img': 'images/Potato_LateBlight.jpg'},
    ],
    'Tomato': [
      {'name': 'Tomato Early blight leaf', 'code': 'Tomato_EarlyBlight', 'img': 'images/Tomato_EarlyBlight.jpg'},
      {'name': 'Tomato leaf late blight', 'code': 'Tomato_LateBlight', 'img': 'images/tomato_late_blight.jpg'},
      {'name': 'Tomato Septoria leaf spot', 'code': 'Tomato_SeptoriaSpot', 'img': 'images/TomatoSeptoriaSpot.jpg'},
      {'name': 'Tomato leaf bacterial spot', 'code': 'TomatoBacterialSpot', 'img': 'images/TomatoBacterialSpot.jpg'},
      {'name': 'Tomato mold leaf', 'code': 'Tomato_LeafMold', 'img': 'images/Tomato_Leaf_Mold.jpg'},
      {'name': 'Tomato leaf mosaic virus', 'code': 'Tomato_MosaicVirus', 'img': 'images/TomatoMosaicVirus.jpg'},  
      {'name': 'Tomato leaf yellow virus', 'code': 'Tomato_YellowLeafCurlVirus', 'img': 'images/TomatoYellowLeafCurlVirus.jpg'},
      {'name': 'Tomato two spotted spider mites leaf', 'code': 'Tomato_SpiderMites', 'img': 'images/TomatoSpiderMites.jpg'},
    ],
    'Grape': [
      {'name': 'grape leaf black rot', 'code': 'Grape_BlackRot', 'img': 'images/GrapeBlackRot.jpg'},
    ],
  };

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diseases = _catalog[_selected] ?? const [];
    final cross = MediaQuery.of(context).size.width < 600 ? 2 : 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PageHeader(title: 'DICTIONARY'),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text('Categories', style: Theme.of(context).textTheme.headlineSmall),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: _catalog.keys.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = _catalog.keys.elementAt(i);
              final selected = cat == _selected;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _selected = cat),
              );
            },
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cross, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.9),
              itemCount: diseases.length,
              itemBuilder: (context, i) {
                final item = diseases[i];
                return _DiseaseCard(
                  name: item['name'] ?? '',
                  subtitle: item['code'] ?? '',
                  imageUrl: item['img']?? '',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DiseaseDetailScreen(item: item))),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  const _PageHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1EB980), Color(0xFF2ECC71)], begin: Alignment.centerLeft, end: Alignment.centerRight),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        const Expanded(child: Text('DICTIONARY', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
        IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())), icon: const Icon(Icons.person_outline, color: Colors.white))
      ]),
    );
  }
}

class _DiseaseCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;
  const _DiseaseCard({required this.name, required this.subtitle, required this.imageUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
              child: (imageUrl.isNotEmpty)
                  ? Image.asset(
                      imageUrl,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(height: 120, color: const Color(0xFFEAEAEA), child: const Icon(Icons.image_not_supported)),
                    )
                  : Container(height: 120, color: const Color(0xFFEAEAEA), child: const Icon(Icons.image)),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.black54)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
