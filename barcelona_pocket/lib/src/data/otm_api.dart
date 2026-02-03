import 'dart:convert';
import 'package:dio/dio.dart';

class OtmApi {
  OtmApi(this._dio);

  final Dio _dio;

  // Cache results from radius call so placeDetail(xid) can work without another OSM request
  final Map<String, _OsmElement> _cache = {};

  Future<List<OtmRadiusItem>> radiusBarcelona({
    int radius = 7000,
    int limit = 200,
  }) async {
    const lat = 41.3851;
    const lon = 2.1734;

    final query = '''
[out:json][timeout:25];
(
  node["tourism"~"attraction|museum|viewpoint"](around:$radius,$lat,$lon);
  way["tourism"~"attraction|museum|viewpoint"](around:$radius,$lat,$lon);
  relation["tourism"~"attraction|museum|viewpoint"](around:$radius,$lat,$lon);

  node["leisure"="park"](around:$radius,$lat,$lon);
  way["leisure"="park"](around:$radius,$lat,$lon);
  relation["leisure"="park"](around:$radius,$lat,$lon);
);
out center tags;
''';

    final resp = await _dio.post(
      'https://overpass-api.de/api/interpreter',
      data: {'data': query},
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        responseType: ResponseType.plain,
      ),
    );

    final map = jsonDecode(resp.data as String) as Map<String, dynamic>;
    final elements = (map['elements'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();

    _cache.clear();

    final items = <OtmRadiusItem>[];
    for (final e in elements) {
      final el = _OsmElement.fromJson(e);
      if (el.name.trim().isEmpty) continue;

      final xid = '${el.type}/${el.id}';
      _cache[xid] = el;

      items.add(OtmRadiusItem(
        xid: xid,
        name: el.name,
        kinds: el.kinds,
        lat: el.lat,
        lon: el.lon,
      ));

      if (items.length >= limit) break;
    }

    return items;
  }

  Future<OtmPlaceDetail> placeDetail(String xid) async {
    final el = _cache[xid];
    if (el == null) {
      // If user opens details after restarting app, cache is empty
      // You can either throw or return minimal info.
      throw Exception('POI not in cache. Re-download list first.');
    }

    String? description;
    String? imageUrl;
    String? website = el.website;

    final wiki = el.wikipediaTag;
    if (wiki != null && wiki.contains(':')) {
      final parts = wiki.split(':');
      final lang = parts.first;
      final title = parts.sublist(1).join(':'); // in case title contains ':'
      final urlTitle = Uri.encodeComponent(title);

      try {
        final w = await _dio.get<Map<String, dynamic>>(
          'https://$lang.wikipedia.org/api/rest_v1/page/summary/$urlTitle',
        );
        final data = w.data ?? const {};
        description = (data['extract'] as String?)?.trim();
        final thumb = data['thumbnail'] as Map?;
        imageUrl = thumb?['source'] as String?;
        final contentUrls = data['content_urls'] as Map?;
        final desktop = contentUrls?['desktop'] as Map?;
        website = website ?? (desktop?['page'] as String?);
      } catch (_) {
        // Ignore wiki failures
      }
    }

    return OtmPlaceDetail(
      xid: xid,
      name: el.name,
      kinds: el.kinds,
      lat: el.lat,
      lon: el.lon,
      description: description,
      imageUrl: imageUrl,
      addressLine: el.addressLine,
      website: website,
    );
  }
}

class _OsmElement {
  _OsmElement({
    required this.type,
    required this.id,
    required this.lat,
    required this.lon,
    required this.name,
    required this.kinds,
    required this.wikipediaTag,
    required this.website,
    required this.addressLine,
  });

  final String type;
  final int id;
  final double lat;
  final double lon;
  final String name;
  final String kinds;
  final String? wikipediaTag;
  final String? website;
  final String? addressLine;

  factory _OsmElement.fromJson(Map<String, dynamic> json) {
    final type = (json['type'] as String?) ?? 'node';
    final id = (json['id'] as num?)?.toInt() ?? 0;

    double lat;
    double lon;
    if (type == 'node') {
      lat = ((json['lat'] as num?) ?? 0).toDouble();
      lon = ((json['lon'] as num?) ?? 0).toDouble();
    } else {
      final center = (json['center'] as Map?) ?? const {};
      lat = ((center['lat'] as num?) ?? 0).toDouble();
      lon = ((center['lon'] as num?) ?? 0).toDouble();
    }

    final tags = (json['tags'] as Map?)?.cast<String, dynamic>() ?? const {};
    final name = (tags['name'] as String?) ?? '';

    final tourism = tags['tourism']?.toString();
    final leisure = tags['leisure']?.toString();
    final historic = tags['historic']?.toString();
    final kinds = [
      if (tourism != null) 'tourism:$tourism',
      if (leisure != null) 'leisure:$leisure',
      if (historic != null) 'historic:$historic',
    ].join(', ');

    final wikipedia = tags['wikipedia'] as String?;
    final website = (tags['website'] as String?) ??
        (tags['contact:website'] as String?) ??
        (tags['url'] as String?);

    String? addressLine;
    final parts = <String>[];
    void add(dynamic v) {
      if (v == null) return;
      final s = v.toString().trim();
      if (s.isNotEmpty) parts.add(s);
    }

    add(tags['addr:street']);
    add(tags['addr:housenumber']);
    add(tags['addr:postcode']);
    add(tags['addr:city']);
    if (parts.isNotEmpty) addressLine = parts.join(', ');

    return _OsmElement(
      type: type,
      id: id,
      lat: lat,
      lon: lon,
      name: name,
      kinds: kinds.isEmpty ? 'poi' : kinds,
      wikipediaTag: wikipedia,
      website: website,
      addressLine: addressLine,
    );
  }
}

class OtmRadiusItem {
  OtmRadiusItem({
    required this.xid,
    required this.name,
    required this.kinds,
    required this.lat,
    required this.lon,
  });

  final String xid;
  final String name;
  final String kinds;
  final double lat;
  final double lon;
}

class OtmPlaceDetail {
  OtmPlaceDetail({
    required this.xid,
    required this.name,
    required this.kinds,
    required this.lat,
    required this.lon,
    this.description,
    this.imageUrl,
    this.addressLine,
    this.website,
  });

  final String xid;
  final String name;
  final String kinds;
  final double lat;
  final double lon;
  final String? description;
  final String? imageUrl;
  final String? addressLine;
  final String? website;
}