import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart';

import '../profile/profile_screen.dart';
import '../dictionary/disease_dictionary_screen.dart';
import '../detect/disease_detection_screen.dart';
import '../history/detection_history_screen.dart';
import '../report/report_screen.dart';
import '../products/product_list_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selected = 0;

  void selectTab(int index) {
    setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _HomeDashboard(),
      const DiseaseDictionaryScreen(),
      const DiseaseDetectionScreen(),
      const DetectionHistoryScreen(),
      const ReportScreen(),
      // Products and Profile are accessed via routes, not bottom nav
    ];
    return Scaffold(
      appBar: null,
      body: pages[_selected],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _selected = 2),
        backgroundColor: Colors.green,
        child: const Icon(Icons.center_focus_strong, color: Colors.white),
      ),
      bottomNavigationBar: SafeArea(
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bottom = MediaQuery.of(context).viewPadding.bottom;
              final showLabels = constraints.maxWidth >= 360;
              return SizedBox(
                height: 68 + bottom,
                child: Row(
                  children: [
                    Expanded(child: _NavIcon(icon: Icons.home_outlined, label: 'Home', selected: _selected == 0, onTap: () => setState(() => _selected = 0), showLabel: showLabels)),
                    Expanded(child: _NavIcon(icon: Icons.book_outlined, label: 'Dictionary', selected: _selected == 1, onTap: () => setState(() => _selected = 1), showLabel: showLabels)),
                    const SizedBox(width: 48),
                    Expanded(child: _NavIcon(icon: Icons.history, label: 'History', selected: _selected == 3, onTap: () => setState(() => _selected = 3), showLabel: showLabels)),
                    Expanded(child: _NavIcon(icon: Icons.assignment_outlined, label: 'Report', selected: _selected == 4, onTap: () => setState(() => _selected = 4), showLabel: showLabels)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool showLabel;
  const _NavIcon({required this.icon, required this.label, required this.selected, required this.onTap, required this.showLabel});

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.green : Colors.black54;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            if (showLabel) ...[
              const SizedBox(height: 2),
              Text(label, style: TextStyle(color: color, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }
}

class _HomeDashboard extends StatefulWidget {
  const _HomeDashboard();

  @override
  State<_HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<_HomeDashboard> {

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final display = (user?.displayName ?? user?.email ?? 'User');

    final products = ProductListScreen.catalog().take(3).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF2EB872), Color(0xFF0F9D58)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(children: [
                    const Text('Welcome Back, ', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Flexible(child: Text(display, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
                  ]),
                ),
                IconButton(
                  icon: const Icon(Icons.person_outline, color: Colors.white),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2EB872), Color(0xFF0F9D58)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [Text('Detect Disease', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)), SizedBox(height: 4), Text('Scan a leaf to identify issues', style: TextStyle(color: Colors.white70))])),
                ElevatedButton(
                  onPressed: () { final h = context.findAncestorStateOfType<_HomeScreenState>(); h?.selectTab(2); },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.green),
                  child: const Text('Start'),
                ),
              ]),
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Detection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                TextButton(onPressed: () { final h = context.findAncestorStateOfType<_HomeScreenState>(); h?.selectTab(3); }, child: const Text('View History')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2))]),
              padding: const EdgeInsets.all(12),
              child: _RecentDetectionsList(uid: user?.uid),
            ),
          ),

          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Featured Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductListScreen())), child: const Text('See All')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, i) {
                final p = products[i];
                return _ProductCard(name: p['name']!, ml: p['ml']!, asset: p['asset']!, disease: p['disease']!, method: p['method']!);
              },
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemCount: products.length,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentDetectionsList extends StatelessWidget {
  final String? uid;
  const _RecentDetectionsList({required this.uid});

  @override
  Widget build(BuildContext context) {
    if (uid == null) {
      return Row(children: const [Icon(Icons.report_problem, color: Colors.orange), SizedBox(width: 8), Expanded(child: Text('Sign in to view your recent detections.', style: TextStyle(color: Colors.black54)))]);
    }
    final q = FirebaseFirestore.instance
        .collection('detections')
        .where('userId', isEqualTo: uid);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: q.snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 48, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
        }
        final docs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(snap.data?.docs ?? const []);
        if (docs.isEmpty) {
          return Row(children: const [Icon(Icons.report_problem, color: Colors.orange), SizedBox(width: 8), Expanded(child: Text('No recent detections. Start a scan to see results here.', style: TextStyle(color: Colors.black54)))]);
        }
        docs.sort((a, b) {
          final ad = a.data();
          final bd = b.data();
          final at = ad['createdAt'];
          final bt = bd['createdAt'];
          DateTime? aTime;
          DateTime? bTime;
          if (at is Timestamp) aTime = at.toDate();
          if (bt is Timestamp) bTime = bt.toDate();
          if (aTime == null && bTime == null) return 0;
          if (aTime == null) return 1;
          if (bTime == null) return -1;
          return bTime.compareTo(aTime);
        });
        final top3 = docs.take(3).toList();
        return Column(children: [
          for (final d in top3) ...[
            _recentItem(context, d.data()),
            if (d != top3.last) const Divider(height: 16),
          ]
        ]);
      },
    );
  }

  Widget _recentItem(BuildContext context, Map<String, dynamic> data) {
    final label = data['final_class_label'] as String? ?? 'Unknown';
    final leaves = (data['leaf_count'] as num?)?.toInt() ?? 0;
    final ts = data['createdAt'];
    String date = '';
    if (ts is Timestamp) {
      final d = ts.toDate();
      date = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
    final infected = (data['infected'] as bool?) == true;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(infected ? Icons.medical_services : Icons.check_circle, color: infected ? Colors.red : Colors.green),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('Leaves: $leaves • $date'),
      onTap: () {
    final h = context.findAncestorStateOfType<_HomeScreenState>();
    h?.selectTab(3);
  },
    );
  }
}

 

 

class _ProductCard extends StatelessWidget {
  final String name;
  final String ml;
  final String asset;
  final String disease;
  final String method;
  const _ProductCard({required this.name, required this.ml, required this.asset, required this.disease, required this.method});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2))]),
      child: InkWell(
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(name),
              content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(height: 120, child: Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 48))),
                const SizedBox(height: 8),
                Text('Size: $ml'),
                Text('Cures: $disease'),
                const SizedBox(height: 8),
                const Text('Method', style: TextStyle(fontWeight: FontWeight.w600)),
                Text(method),
              ]),
              actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Align(alignment: Alignment.topRight, child: Container(decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: const Text('Featured', style: TextStyle(color: Colors.white, fontSize: 10)))),
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(asset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.medical_services, size: 48, color: Colors.green)))),
            const SizedBox(height: 12),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(ml, style: const TextStyle(color: Colors.black54)),
          ]),
        ),
      ),
    );
  }
}
