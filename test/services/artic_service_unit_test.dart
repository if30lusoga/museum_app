import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:museum_app/services/artic_service.dart';

// shaped like the real api response, one artwork has no color, one has no image
const String sampleBody = '''
{"data":[
  {"id":27992,"title":"A Sunday on La Grande Jatte","date_display":"1884-86",
   "artist_display":"Georges Seurat (French, 1859-1891)","is_public_domain":true,
   "color":{"h":59,"l":52,"s":12},"image_id":"2d48"},
  {"id":17229,"title":"The Scream","date_display":"1895",
   "artist_display":"Edvard Munch\\nNorwegian, 1863-1944","is_public_domain":true,
   "image_id":"3b37","color":null},
  {"id":1,"title":"No image","date_display":"","artist_display":"Nobody",
   "is_public_domain":true,"image_id":null,"color":null}
]}
''';

void main() {
  group('Testing parseArtworks', () {
    test('Testing artworks without an image are skipped', () {
      final artworks = parseArtworks(sampleBody);

      expect(artworks.length, 2);
      expect(artworks.map((a) => a.id), [27992, 17229]);
    });

    test('Testing color is read and may be missing', () {
      final artworks = parseArtworks(sampleBody);

      expect(artworks[0].color?.h, 59);
      expect(artworks[1].color, isNull);
    });

    test('Testing artist text and image url', () {
      final artworks = parseArtworks(sampleBody);

      expect(artworks[1].artist, 'Edvard Munch, Norwegian, 1863-1944');
      expect(
        artworks[0].imageUrl(width: 200),
        'https://www.artic.edu/iiif/2/2d48/full/200,/0/default.jpg',
      );
    });
  });

  group('Testing ArticService', () {
    test('Testing a 200 response returns artworks', () async {
      final service = ArticService(
        MockClient((_) async => http.Response(sampleBody, 200)),
      );

      final artworks = await service.searchArtworks('impressionism');

      expect(artworks.length, 2);
    });

    test('Testing the request asks for public domain matches', () async {
      late Uri seen;
      final service = ArticService(
        MockClient((request) async {
          seen = request.url;
          return http.Response(sampleBody, 200);
        }),
      );

      await service.searchArtworks('impressionism');

      expect(seen.queryParameters['q'], 'impressionism');
      expect(seen.queryParameters['query[term][is_public_domain]'], 'true');
    });

    test('Testing a non-200 response throws', () {
      final service = ArticService(
        MockClient((_) async => http.Response('nope', 500)),
      );

      expect(service.searchArtworks('impressionism'), throwsException);
    });
  });
}
