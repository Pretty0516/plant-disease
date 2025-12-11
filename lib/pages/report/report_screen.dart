import 'package:flutter/material.dart';
import '../profile/profile_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _plantName = TextEditingController();
  final _diseaseName = TextEditingController();
  final _confidence = TextEditingController();
  final _symptoms = TextEditingController();
  final _recommendation = TextEditingController();
  final _notes = TextEditingController();
  bool _loadingStats = true;
  int _total = 0;
  int _detected = 0;
  int _notDetected = 0;
  int _monthScans = 0;
  int _monthInfected = 0;
  String _monthCommon = '';

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) { setState(() { _total = 0; _detected = 0; _notDetected = 0; _loadingStats = false; }); return; }
    try {
      final snap = await FirebaseFirestore.instance.collection('detections').where('userId', isEqualTo: uid).get();
      final docs = snap.docs;
      int d = 0;
      int nd = 0;
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      int mScans = 0;
      int mInf = 0;
      final freq = <String, int>{};
      for (final doc in docs) {
        final data = doc.data();
        final flag = data['detected'] as bool?;
        if (flag == true) {
          d++;
        } else {
          nd++;
        }
        final ts = data['createdAt'];
        DateTime? created;
        if (ts is Timestamp) { created = ts.toDate(); }
        if (created != null && !created.isBefore(monthStart)) {
          mScans++;
          if ((data['infected'] as bool?) == true) mInf++;
          final lab = data['final_class_label'] as String?;
          if (lab != null && lab.isNotEmpty) { freq[lab] = (freq[lab] ?? 0) + 1; }
        }
      }
      String common = '';
      if (freq.isNotEmpty) {
        final entry = freq.entries.reduce((a, b) => a.value >= b.value ? a : b);
        common = _friendly(entry.key);
      }
      setState(() { _total = docs.length; _detected = d; _notDetected = nd; _monthScans = mScans; _monthInfected = mInf; _monthCommon = common; _loadingStats = false; });
    } catch (_) {
      setState(() { _total = 0; _detected = 0; _notDetected = 0; _loadingStats = false; });
    }
  }

  @override
  void dispose() {
    _plantName.dispose();
    _diseaseName.dispose();
    _confidence.dispose();
    _symptoms.dispose();
    _recommendation.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            const _PageHeader(title: 'REPORT'),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _StatCard(icon: Icons.calendar_month, title: 'Scans', value: '$_monthScans', color: const Color(0xFF43A047))),
              const SizedBox(width: 8),
              Expanded(child: _StatCard(icon: Icons.medical_services, title: 'Infected', value: '$_monthInfected', color: const Color(0xFFE53935))),
              const SizedBox(width: 8),
              Expanded(child: _StatCard(icon: Icons.local_hospital, title: 'Most Common', value: _monthCommon.isEmpty ? 'N/A' : _monthCommon, color: const Color(0xFF1E88E5))),
            ]),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Detection Stats', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  if (_loadingStats) const SizedBox(height: 24, child: Center(child: CircularProgressIndicator(strokeWidth: 2))) else Column(children: [
                    _BarChart(total: _total, detected: _detected, notDetected: _notDetected),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: Text('Total: $_total')),
                      Expanded(child: Text('Detected: $_detected')),
                      Expanded(child: Text('Not Detected: $_notDetected')),
                    ]),
                  ]),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            
          ],
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final int total;
  final int detected;
  final int notDetected;
  const _BarChart({required this.total, required this.detected, required this.notDetected});

  @override
  Widget build(BuildContext context) {
    final maxVal = [total, detected, notDetected].reduce((a, b) => a > b ? a : b);
    final hTotal = maxVal == 0 ? 0.0 : (total / maxVal) * 120.0;
    final hDetected = maxVal == 0 ? 0.0 : (detected / maxVal) * 120.0;
    final hNot = maxVal == 0 ? 0.0 : (notDetected / maxVal) * 120.0;
    return SizedBox(
      height: 160,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _bar(context, hTotal, const LinearGradient(colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)]), 'Total', total),
          _bar(context, hDetected, const LinearGradient(colors: [Color(0xFF66BB6A), Color(0xFF43A047)]), 'Detected', detected),
          _bar(context, hNot, const LinearGradient(colors: [Color(0xFFEF5350), Color(0xFFE53935)]), 'Not Detected', notDetected),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, double h, Gradient gradient, String label, int value) {
    return Column(children: [
      Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Stack(alignment: Alignment.bottomCenter, children: [
            Container(width: 44, height: h, decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))])),
            Positioned(top: 0, child: Text('$value', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
          ]),
        ),
      ),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(fontSize: 12)),
    ]);
  }
}

String _friendly(String code) {
  final parts = code.split('_');
  if (parts.length <= 1) return _cap(code.replaceAll('_', ' '));
  final rest = parts.sublist(1).join(' ');
  return _cap(rest);
}

String _cap(String s) {
  return s.split(' ').map((w) => w.isEmpty ? w : (w[0].toUpperCase() + w.substring(1).toLowerCase())).join(' ');
}


class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  const _StatCard({required this.icon, required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3))]),
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ])),
      ]),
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
        Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
        IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())), icon: const Icon(Icons.person_outline, color: Colors.white))
      ]),
    );
  }
}
