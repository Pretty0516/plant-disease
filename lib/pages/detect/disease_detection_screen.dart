import 'dart:typed_data';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../detection/model_stub.dart';
import '../profile/profile_screen.dart';

class DiseaseDetectionScreen extends StatefulWidget {
  const DiseaseDetectionScreen({super.key});

  @override
  State<DiseaseDetectionScreen> createState() => _DiseaseDetectionScreenState();
}

class _DiseaseDetectionScreenState extends State<DiseaseDetectionScreen> {
  Uint8List? _imageBytes;
  DetectionSummary? _summary;
  bool _running = false;
  String? _imagePath;
  CameraController? _controller;
  Timer? _timer;
  bool _live = false;

  Future<void> _startLive() async {
    if (_live || _running) return;
    setState(() { _summary = null; _imageBytes = null; _imagePath = null; });
    final cams = await availableCameras();
    final cam = cams.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cams.first);
    final ctrl = CameraController(cam, ResolutionPreset.medium, enableAudio: false);
    await ctrl.initialize();
    setState(() { _controller = ctrl; _live = true; });
    _timer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!_live || _controller == null || _running) return;
      try {
        setState(() { _running = true; });
        final file = await _controller!.takePicture();
        final bytes = await file.readAsBytes();
        final savedPath = await _persistImage(bytes);
        DetectionSummary s;
        try {
          s = await fetchDetectionFromApi(bytes);
        } catch (_) {
          s = await runDiseasePipeline(bytes);
        }
        setState(() { _imageBytes = bytes; _imagePath = savedPath; _summary = s; });
        await _saveDetection(s, imagePath: savedPath);
      } catch (_) {
      } finally {
        setState(() { _running = false; });
      }
    });
  }

  Future<String> _persistImage(Uint8List bytes) async {
    final dir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${dir.path}/images');
    if (!await imagesDir.exists()) { await imagesDir.create(recursive: true); }
    final ts = DateTime.now().millisecondsSinceEpoch;
    final path = '${imagesDir.path}/detect_$ts.jpg';
    final f = File(path);
    await f.writeAsBytes(bytes, flush: true);
    return path;
  }

  Future<void> _saveDetection(DetectionSummary s, {String? imagePath}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final infected = s.finalClassLabel != 'Healthy' && s.leafCount > 0;
    final data = {
      'userId': uid,
      'final_class_label': s.finalClassLabel,
      'leaf_count': s.leafCount,
      'preprocess_ms': s.preprocessMs,
      'inference_ms': s.inferenceMs,
      'postprocess_ms': s.postprocessMs,
      'image_shape': s.imageShape,
      'detected': s.leafCount > 0,
      'infected': infected,
      'image_path': imagePath,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await FirebaseFirestore.instance.collection('detections').add(data);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PageHeader(title: 'DETECTION'),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _running || _live ? null : _startLive, child: (_running || _live) ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Start Live')),
          const SizedBox(height: 12),
          if (_controller != null && _controller!.value.isInitialized && _live)
            AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: Stack(children: [
                CameraPreview(_controller!),
                if (_summary?.boxes.isNotEmpty ?? false)
                  Positioned.fill(child: CustomPaint(painter: _BoxPainter(_summary!.boxes, _summary!.imageWidth, _summary!.imageHeight))),
                if (_running)
                  Positioned.fill(child: Container(color: Colors.black26, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: const [SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)), SizedBox(height: 8), Text('Detecting...', style: TextStyle(color: Colors.white))])))),
              ]),
            ),
          if (_imageBytes != null && !_live)
            LayoutBuilder(builder: (context, constraints) {
              final w = constraints.maxWidth;
              return Stack(children: [
                ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(_imageBytes!, fit: BoxFit.cover, width: w)),
                if (_summary?.boxes.isNotEmpty ?? false)
                  Positioned.fill(child: CustomPaint(painter: _BoxPainter(_summary!.boxes, _summary!.imageWidth, _summary!.imageHeight))),
              ]);
            }),
          const SizedBox(height: 12),
          if (_summary != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('image 1/1 ${_imagePath ?? 'selected'}: ${_summary!.imageShape}', style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 6),
                    Text('Final class: ${_summary!.finalClassLabel}', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text('Leaf count: ${_summary!.leafCount}'),
                    const SizedBox(height: 6),
                    Text('Speed: ${_summary!.preprocessMs.toStringAsFixed(1)}ms preprocess, ${_summary!.inferenceMs.toStringAsFixed(1)}ms inference, ${_summary!.postprocessMs.toStringAsFixed(1)}ms postprocess'),
                    const SizedBox(height: 8),
                    ...List.generate(_summary!.leafCount, (i) {
                      final id = _summary!.classes.isNotEmpty ? _summary!.classes[(i < _summary!.classes.length) ? i : _summary!.classes.length - 1] : 0;
                      final name = (id >= 0 && id < CLASS_LIST.length) ? CLASS_LIST[id] : 'Unknown';
                      return Text('Leaf ${i+1}: $name');
                    }),
                    const SizedBox(height: 8),
                    Text('Total leaves detected: ${_summary!.leafCount}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          const _HowToDetectModule(),
        ],
      ),
    );
  }
}

class _HowToDetectModule extends StatelessWidget {
  const _HowToDetectModule();

  @override
  Widget build(BuildContext context) {
    final steps = const [
      'Point the camera at affected leaves or fruit.',
      'Ensure good lighting with minimal motion blur.',
      'Avoid shadows and obstructions covering symptoms.',
      'Tap Scan to capture and run detection.',
      'Review the result and compare with dictionary details.',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How To Detect', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...steps.map((s) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [const Icon(Icons.check_circle, color: Colors.green), const SizedBox(width: 8), Expanded(child: Text(s))]))),
          ],
        ),
      ),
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

class _BoxPainter extends CustomPainter {
  final List<Rect> boxes;
  final int imgw;
  final int imgh;
  _BoxPainter(this.boxes, this.imgw, this.imgh);
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / (imgw <= 0 ? size.width : imgw.toDouble());
    final sy = size.height / (imgh <= 0 ? size.height : imgh.toDouble());
    final p = Paint()
      ..color = const Color(0xFF43A047)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final b in boxes) {
      final r = Rect.fromLTWH(b.left * sx, b.top * sy, b.width * sx, b.height * sy);
      canvas.drawRect(r, p);
    }
  }
  @override
  bool shouldRepaint(covariant _BoxPainter old) {
    return old.boxes != boxes || old.imgw != imgw || old.imgh != imgh;
  }
}
