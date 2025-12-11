import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'detection_history_detail_screen.dart';
import '../profile/profile_screen.dart';

class DetectionHistoryScreen extends StatelessWidget {
  const DetectionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final query = FirebaseFirestore.instance
        .collection('detections')
        .where('userId', isEqualTo: uid);
    return Column(children: [
      const SizedBox(height: 8),
      const _PageHeader(title: 'HISTORY'),
      Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return const Center(child: Text('Failed to load history'));
        }
        final docs = snap.data?.docs ?? const [];
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final data = docs[i].data();
            final label = data['final_class_label'] as String? ?? 'Unknown';
            final leaves = (data['leaf_count'] as num?)?.toInt() ?? 0;
            final infected = (data['infected'] as bool?) == true;
            final ts = data['createdAt'];
            String date = '';
            if (ts is Timestamp) {
              final d = ts.toDate();
              date = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
            }
            return Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))]),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 64, height: 64, child: _thumb(data))),
                title: Row(children: [
                  Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
                  _statusChip(infected ? 'Infected' : 'Healthy', infected ? const Color(0xFFE53935) : const Color(0xFF43A047)),
                ]),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('Leaves: $leaves • $date'),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetectionHistoryDetailScreen(data: data))),
              ),
            );
          },
        );
      },
    ))]);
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
        Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
        IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())), icon: const Icon(Icons.person_outline, color: Colors.white))
      ]),
    );
  }
}
Widget _thumb(Map<String, dynamic> data) {
  final p = data['image_path'] as String?;
  if (p != null && p.isNotEmpty) {
    final f = File(p);
    if (f.existsSync()) return ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(f, fit: BoxFit.cover));
  }
  return Container(decoration: BoxDecoration(color: const Color(0xFFEAEAEA), borderRadius: BorderRadius.circular(8)), child: Icon((data['infected'] as bool?) == true ? Icons.medical_services : Icons.check_circle, color: (data['infected'] as bool?) == true ? Colors.red : Colors.green));
}

Widget _statusChip(String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color)),
    child: Text(text, style: TextStyle(color: color, fontSize: 12)),
  );
}
