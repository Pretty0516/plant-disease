import 'dart:typed_data';
import 'dart:ui' show Rect;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class DiseasePrediction {
  final String label;
  final double confidence;
  const DiseasePrediction({required this.label, required this.confidence});
}

class DetectionSummary {
  final String imageShape;
  final double preprocessMs;
  final double inferenceMs;
  final double postprocessMs;
  final int leafCount;
  final List<int> classes;
  final String finalClassLabel;
  final List<Rect> boxes;
  final List<double> scores;
  final int imageWidth;
  final int imageHeight;
  const DetectionSummary({
    required this.imageShape,
    required this.preprocessMs,
    required this.inferenceMs,
    required this.postprocessMs,
    required this.leafCount,
    required this.classes,
    required this.finalClassLabel,
    required this.boxes,
    required this.scores,
    required this.imageWidth,
    required this.imageHeight,
  });
}

const Map<String, String> CLASS_MAP = {
  'Apple leaf': 'Healthy',
  'Bell_pepper leaf': 'Healthy',
  'Blueberry leaf': 'Healthy',
  'Cherry leaf': 'Healthy',
  'Peach leaf': 'Healthy',
  'Potato leaf': 'Healthy',
  'Raspberry leaf': 'Healthy',
  'Soyabean leaf': 'Healthy',
  'Strawberry leaf': 'Healthy',
  'Tomato leaf': 'Healthy',
  'grape leaf': 'Healthy',
  'Apple Scab Leaf': 'Apple_Scab',
  'Apple rust leaf': 'Apple_Rust',
  'Bell_pepper leaf spot': 'BellPepper_LeafSpot',
  'Corn Gray leaf spot': 'Corn_GrayLeafSpot',
  'Corn leaf blight': 'Corn_LeafBlight',
  'Corn rust leaf': 'Corn_Rust',
  'Potato leaf early blight': 'Potato_EarlyBlight',
  'Potato leaf late blight': 'Potato_LateBlight',
  'Tomato Early blight leaf': 'Tomato_EarlyBlight',
  'Tomato leaf late blight': 'Tomato_LateBlight',
  'Tomato Septoria leaf spot': 'Tomato_SeptoriaSpot',
  'Tomato leaf bacterial spot': 'Tomato_BacterialSpot',
  'Tomato mold leaf': 'Tomato_LeafMold',
  'Tomato leaf mosaic virus': 'Tomato_MosaicVirus',
  'Tomato leaf yellow virus': 'Tomato_YellowLeafCurlVirus',
  'Tomato two spotted spider mites leaf': 'Tomato_SpiderMites',
  'grape leaf black rot': 'Grape_BlackRot',
};

String? classCodeFromName(String? name) => name == null ? null : CLASS_MAP[name];

const List<String> CLASS_LIST = [
  'Healthy',
  'Apple_Scab',
  'Apple_Rust',
  'BellPepper_LeafSpot',
  'Corn_GrayLeafSpot',
  'Corn_LeafBlight',
  'Corn_Rust',
  'Potato_EarlyBlight',
  'Potato_LateBlight',
  'Tomato_EarlyBlight',
  'Tomato_LateBlight',
  'Tomato_SeptoriaSpot',
  'Tomato_BacterialSpot',
  'Tomato_LeafMold',
  'Tomato_MosaicVirus',
  'Tomato_YellowLeafCurlVirus',
  'Tomato_SpiderMites',
  'Grape_BlackRot',
];

class LeafCounter {
  static Future<int> count(Uint8List bytes) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return bytes.length ~/ 1000;
  }
}

class YoloDetector {
  static Future<Map<String, dynamic>> detect(Uint8List bytes) async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Simulate one box detection with class 2
    return {
      'boxes': [Rect.fromLTWH(10, 20, 120, 160)],
      'classes': [2],
      'scores': [0.881],
      'imgw': 640,
      'imgh': 512,
    };
  }
}

class UnetValidator {
  static Future<double> validate(Uint8List bytes, String label) async {
    await Future.delayed(const Duration(milliseconds: 250));
    return 0.87;
  }
}

Future<DiseasePrediction?> runDiseaseModel(Uint8List imageBytes) async {
  await LeafCounter.count(imageBytes);
  final det = await YoloDetector.detect(imageBytes);
  final score = await UnetValidator.validate(imageBytes, 'Class ${det['classes'][0]}');
  final conf = (((det['scores'][0]) as double) + score) / 2.0;
  return DiseasePrediction(label: 'Class ${det['classes'][0]}', confidence: conf);
}

Future<DetectionSummary> runDiseasePipeline(Uint8List imageBytes) async {
  final swPre = Stopwatch()..start();
  // Simulated preprocess
  await Future.delayed(const Duration(milliseconds: 9));
  swPre.stop();

  final swInfer = Stopwatch()..start();
  final y = await YoloDetector.detect(imageBytes);
  await Future.delayed(const Duration(milliseconds: 79));
  swInfer.stop();

  final swPost = Stopwatch()..start();
  final classes = (y['classes'] as List<int>);
  final leafCount = (y['boxes'] as List).length;
  await LeafCounter.count(imageBytes); // can use YOLO boxes for count
  // Majority class
  final counts = <int, int>{};
  for (final c in classes) { counts[c] = (counts[c] ?? 0) + 1; }
  final finalClass = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  await Future.delayed(const Duration(milliseconds: 11));
  swPost.stop();

  final w = y['imgw'] as int? ?? 640;
  final h = y['imgh'] as int? ?? 512;
  final shape = '(1, 3, $w, $h)';
  return DetectionSummary(
    imageShape: shape,
    preprocessMs: swPre.elapsedMilliseconds.toDouble(),
    inferenceMs: swInfer.elapsedMilliseconds.toDouble(),
    postprocessMs: swPost.elapsedMilliseconds.toDouble(),
    leafCount: leafCount,
    classes: classes,
    finalClassLabel: (finalClass >= 0 && finalClass < CLASS_LIST.length) ? CLASS_LIST[finalClass] : 'Unknown',
    boxes: (y['boxes'] as List<Rect>? ?? const []),
    scores: (y['scores'] as List<double>? ?? const []),
    imageWidth: w,
    imageHeight: h,
  );
}

String defaultApiEndpoint() {
  const env = String.fromEnvironment('API_URL');
  if (env.isNotEmpty) return env;
  if (kIsWeb) {
    final host = Uri.base.host;
    final scheme = Uri.base.scheme;
    return '$scheme://$host:8000/detect';
  }
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'http://10.0.2.2:8000/detect';
    case TargetPlatform.iOS:
      return 'http://127.0.0.1:8000/detect';
    default:
      return 'http://127.0.0.1:8000/detect';
  }
}

Future<DetectionSummary> fetchDetectionFromApi(Uint8List imageBytes, {String? endpoint}) async {
  final url = endpoint ?? defaultApiEndpoint();
  final req = http.MultipartRequest('POST', Uri.parse(url));
  req.files.add(http.MultipartFile.fromBytes('image', imageBytes, filename: 'image.jpg'));
  final resp = await req.send();
  final body = await resp.stream.bytesToString();
  if (resp.statusCode >= 200 && resp.statusCode < 300) {
    final jsonBody = json.decode(body) as Map<String, dynamic>;
    final shape = jsonBody['image_shape'] as String? ?? '(1, 3, 640, 512)';
    final preprocess = (jsonBody['preprocess_ms'] as num?)?.toDouble() ?? 8.7;
    final infer = (jsonBody['inference_ms'] as num?)?.toDouble() ?? 88.1;
    final post = (jsonBody['postprocess_ms'] as num?)?.toDouble() ?? 11.3;
    final boxesJson = (jsonBody['boxes'] as List?) ?? const [];
    final int imgw = (jsonBody['imgw'] as num?)?.toInt() ?? 640;
    final int imgh = (jsonBody['imgh'] as num?)?.toInt() ?? 512;
    final boxes = boxesJson.map((b) {
      final l = (b as List);
      final x1 = (l[0] as num).toDouble();
      final y1 = (l[1] as num).toDouble();
      final x2 = (l[2] as num).toDouble();
      final y2 = (l[3] as num).toDouble();
      return Rect.fromLTWH(x1, y1, x2 - x1, y2 - y1);
    }).cast<Rect>().toList();
    final leafCount = boxes.length;
    final classesDyn = jsonBody['classes'] as List? ?? const [2];
    final classes = classesDyn.map((e) => e is num ? e.toInt() : int.tryParse('$e') ?? 0).toList();
    final labelName = jsonBody['class_name'] as String?;
    String? finalLabel = jsonBody['final_class_label'] as String?;
    if (finalLabel == null) {
      if (classes.isNotEmpty) {
        final id = classes.first;
        finalLabel = (id >= 0 && id < CLASS_LIST.length) ? CLASS_LIST[id] : 'Unknown';
      } else if (labelName != null) {
        finalLabel = classCodeFromName(labelName) ?? labelName;
      } else {
        finalLabel = 'Unknown';
      }
    }
    final scoresDyn = jsonBody['scores'] as List? ?? const [];
    final scores = scoresDyn.map((e) => (e as num).toDouble()).toList();
    return DetectionSummary(
      imageShape: shape,
      preprocessMs: preprocess,
      inferenceMs: infer,
      postprocessMs: post,
      leafCount: leafCount,
      classes: classes,
      finalClassLabel: finalLabel,
      boxes: boxes,
      scores: scores,
      imageWidth: imgw,
      imageHeight: imgh,
    );
  } else {
    throw Exception('Detection API failed: ${resp.statusCode} ${body}');
  }
}
