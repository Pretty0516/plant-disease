import 'dart:math';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StorePlace {
  final String name;
  final double lat;
  final double lon;
  final double distanceMeters;
  StorePlace({required this.name, required this.lat, required this.lon, required this.distanceMeters});
}

double _haversine(double lat1, double lon1, double lat2, double lon2) {
  const R = 6371000.0;
  final dLat = (lat2 - lat1) * pi / 180;
  final dLon = (lon2 - lon1) * pi / 180;
  final a = sin(dLat / 2) * sin(dLat / 2) + cos(lat1 * pi / 180) * cos(lat2 * pi / 180) * sin(dLon / 2) * sin(dLon / 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return R * c;
}

Future<List<StorePlace>> fetchNearbyStores(double lat, double lon, {int radiusMeters = 2000}) async {
  final query = '[out:json];(node["shop"="supermarket"](around:$radiusMeters,$lat,$lon);node["shop"="garden_centre"](around:$radiusMeters,$lat,$lon);node["shop"="florist"](around:$radiusMeters,$lat,$lon););out body;';
  final url = Uri.parse('https://overpass-api.de/api/interpreter?data=$query');
  final resp = await http.get(url);
  if (resp.statusCode != 200) return [];
  final data = json.decode(resp.body) as Map<String, dynamic>;
  final elements = (data['elements'] as List<dynamic>?) ?? [];
  final list = <StorePlace>[];
  for (final e in elements) {
    final name = (e['tags'] != null && e['tags']['name'] != null) ? e['tags']['name'] as String : 'Unnamed store';
    final la = (e['lat'] as num?)?.toDouble();
    final lo = (e['lon'] as num?)?.toDouble();
    if (la == null || lo == null) continue;
    final d = _haversine(lat, lon, la, lo);
    list.add(StorePlace(name: name, lat: la, lon: lo, distanceMeters: d));
  }
  list.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return list;
}
