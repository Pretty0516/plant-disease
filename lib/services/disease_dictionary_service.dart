import 'dart:convert';
import 'package:http/http.dart' as http;

const String kDictionaryApiUrl = '';

Future<List<Map<String, String>>> loadDictionary() async {
  if (kDictionaryApiUrl.isEmpty) {
    final wiki = await _loadFromWikipedia();
    return wiki.isNotEmpty ? wiki : _sample;
  }
  try {
    final resp = await http.get(Uri.parse(kDictionaryApiUrl));
    if (resp.statusCode != 200) return _sample;
    final body = json.decode(resp.body);
    final list = body is List ? body : (body is Map && body['items'] is List ? body['items'] : []);
    if (list is! List) return _sample;
    final out = <Map<String, String>>[];
    for (final e in list) {
      if (e is! Map) continue;
      final m = Map<String, String>.from({
        'name': _pickString(e, ['name', 'title', 'label']),
        'subtitle': _pickString(e, ['subtitle', 'type', 'category']),
        'image': _pickString(e, ['image', 'image_url', 'thumbnail']),
        'definition': _pickString(e, ['definition', 'description', 'desc']),
        'effects': _pickString(e, ['effects', 'impact']),
        'pattern': _pickString(e, ['pattern', 'symptoms']),
        'cure': _pickString(e, ['cure', 'treatment', 'solution']),
      }..removeWhere((k, v) => v.isEmpty));
      if (m['name'] != null) out.add(m);
    }
    return out.isNotEmpty ? out : _sample;
  } catch (_) {
    return _sample;
  }
}

String _pickString(Map e, List<String> keys) {
  for (final k in keys) {
    final v = e[k];
    if (v is String && v.isNotEmpty) return v;
  }
  return '';
}

Future<List<Map<String, String>>> _loadFromWikipedia() async {
  try {
    final catUrl = Uri.parse('https://en.wikipedia.org/w/api.php?action=query&list=categorymembers&cmtitle=Category:Plant_diseases&cmlimit=40&format=json&origin=*');
    final resp = await http.get(catUrl);
    if (resp.statusCode != 200) return [];
    final data = json.decode(resp.body) as Map<String, dynamic>;
    final members = (data['query']?['categorymembers'] as List?) ?? [];
    final titles = members.map((m) => (m as Map)['title'] as String?).whereType<String>().toList();
    final out = <Map<String, String>>[];
    for (final t in titles) {
      final sUrl = Uri.parse('https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(t)}');
      final sResp = await http.get(sUrl);
      if (sResp.statusCode != 200) continue;
      final sData = json.decode(sResp.body) as Map<String, dynamic>;
      final name = (sData['title'] as String?) ?? t;
      final extract = (sData['extract'] as String?) ?? '';
      final thumb = (sData['thumbnail'] is Map && (sData['thumbnail']['source'] is String)) ? sData['thumbnail']['source'] as String : '';
      out.add({
        'name': name,
        'subtitle': 'Plant Disease',
        'image': thumb,
        'definition': extract,
      });
    }
    return out;
  } catch (_) {
    return [];
  }
}

final List<Map<String, String>> _sample = [
  {
    'name': 'Powdery Mildew',
    'subtitle': 'Fungal Disease',
    'image': 'https://images.unsplash.com/photo-1528826760155-3fd3cf211e4c?q=80&w=640&auto=format&fit=crop',
    'definition': 'A fungal disease characterized by white powdery growth on leaf surfaces.',
    'effects': 'Reduced photosynthesis, leaf distortion, premature leaf drop.',
    'pattern': 'White powder starts on older leaves, spreads under dry, warm conditions.',
    'cure': 'Prune affected leaves, improve airflow, apply sulfur or potassium bicarbonate.'
  },
  {
    'name': 'Late Blight',
    'subtitle': 'Oomycete Disease',
    'image': 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?q=80&w=640&auto=format&fit=crop',
    'definition': 'A destructive disease of potatoes and tomatoes causing dark, water-soaked lesions.',
    'effects': 'Rapid tissue decay, fruit rot, crop loss in humid conditions.',
    'pattern': 'Irregular dark lesions with pale halos; thrives in cool, wet weather.',
    'cure': 'Remove infected tissue, avoid overhead watering, apply copper-based fungicides.'
  },
  {
    'name': 'Leaf Spot',
    'subtitle': 'Fungal/Bacterial',
    'image': 'https://images.unsplash.com/photo-1543362906-acfc16c67564?q=80&w=640&auto=format&fit=crop',
    'definition': 'Discrete spots on leaves caused by multiple pathogens.',
    'effects': 'Aesthetic damage, reduced vigor in severe cases.',
    'pattern': 'Small circular spots; may coalesce and lead to yellowing.',
    'cure': 'Sanitize tools, improve airflow, apply chlorothalonil or neem oil.'
  },
  {
    'name': 'Rust',
    'subtitle': 'Fungal Disease',
    'image': 'https://images.unsplash.com/photo-1542626991-d0b6da370b84?q=80&w=640&auto=format&fit=crop',
    'definition': 'Orange-brown pustules on leaves and stems caused by rust fungi.',
    'effects': 'Leaf yellowing, defoliation, reduced yield.',
    'pattern': 'Pustules on undersides; spores spread in humid conditions.',
    'cure': 'Remove infected tissue, rotate crops, use myclobutanil where labeled.'
  },
  {
    'name': 'Anthracnose',
    'subtitle': 'Fungal Disease',
    'image': 'https://images.unsplash.com/photo-1524594227082-7e37d8fa46b4?q=80&w=640&auto=format&fit=crop',
    'definition': 'Dark, sunken lesions on fruit, stems, and leaves caused by Colletotrichum spp.',
    'effects': 'Fruit rot, stem cankers, reduced market quality.',
    'pattern': 'Sunken black lesions that expand under warm, wet conditions.',
    'cure': 'Remove infected fruit, improve sanitation, apply appropriate fungicides.'
  },
];
