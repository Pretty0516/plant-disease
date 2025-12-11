import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DetectionHistoryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const DetectionHistoryDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final label = data['final_class_label'] as String? ?? 'Unknown';
    final leaves = (data['leaf_count'] as num?)?.toInt() ?? 0;
    final infected = (data['infected'] as bool?) == true;
    final path = data['image_path'] as String?;
    final pre = (data['preprocess_ms'] as num?)?.toDouble();
    final inf = (data['inference_ms'] as num?)?.toDouble();
    final post = (data['postprocess_ms'] as num?)?.toDouble();
    final ts = data['createdAt'];
    String date = '';
    if (ts is Timestamp) {
      final d = ts.toDate();
      date = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Detection Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (path != null && path.isNotEmpty && File(path).existsSync())
            Container(
              decoration: BoxDecoration(color: const Color(0xFFDFF5E3), borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4))]),
              child: Stack(children: [
                ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(path), fit: BoxFit.cover)),
                Positioned(left: 12, bottom: 12, child: _pill(label)),
                Positioned(right: 12, bottom: 12, child: _pill(infected ? 'Infected' : 'Healthy')),
              ]),
            ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(color: const Color(0xFFDFF5E3), borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3))]),
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              _row(Icons.local_hospital, 'Infection Class', label),
              const Divider(),
              _row(Icons.check_circle, 'Status', infected ? 'Infected' : 'Healthy'),
              const Divider(),
              _row(Icons.eco, 'Leaves Detected', '$leaves'),
              if (date.isNotEmpty) ...[
                const Divider(),
                _row(Icons.calendar_today, 'Date', date),
              ],
            ]),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(color: const Color(0xFFDFF5E3), borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3))]),
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Performance', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black)),
              const SizedBox(height: 8),
              if (pre != null && inf != null && post != null)
                Text('${pre.toStringAsFixed(1)}ms preprocess • ${inf.toStringAsFixed(1)}ms inference • ${post.toStringAsFixed(1)}ms postprocess', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Image Shape: ${data['image_shape'] ?? '-'}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _row(IconData icon, String k, String v) {
    return Row(children: [
      Icon(icon, color: Colors.black),
      const SizedBox(width: 12),
      SizedBox(width: 150, child: Text(k, style: const TextStyle(color: Colors.black))),
      Expanded(child: Text(v, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
    ]);
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFDFF5E3), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black)),
    );
  }
}
