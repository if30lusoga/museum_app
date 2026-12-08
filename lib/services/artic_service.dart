import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models.dart';

/// skips artworks that have no image
List<Artwork> parseArtworks(String body) {
  final root = jsonDecode(body) as Map<String, dynamic>;
  final data = (root['data'] as List).cast<Map<String, dynamic>>();
  return data
      .where((j) => j['image_id'] != null)
      .map(Artwork.fromJson)
      .toList(); 
}

/// small client for the AIC public API
class ArticService {
  final http.Client _client;
  static const _host = 'api.artic.edu';

  ArticService(this._client);

  Future<List<Artwork>> searchArtworks(String query, {int limit = 24}) async {
    //await Future<void>.delayed(const Duration(seconds: 4)); loading state demo 
    final uri = Uri.https(_host, '/api/v1/artworks/search', {
      'q': query,
      'limit': '$limit',
      'fields':
          'id,title,artist_display,date_display,image_id,is_public_domain,color',
      'query[term][is_public_domain]': 'true',
    });
    final r = await _client.get(uri);
    if (r.statusCode != 200) {
      throw Exception('Artworks ${r.statusCode}');
    }
    return compute(parseArtworks, r.body);
  }
}
