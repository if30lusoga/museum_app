import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:museum_app/models.dart';
import 'package:museum_app/services/artic_service.dart';

/// service that never touches the network
class FakeArticService extends ArticService {
  final Future<List<Artwork>> Function(String query) onSearch;

  FakeArticService(this.onSearch)
      : super(MockClient((_) async => http.Response('{}', 200)));

  @override
  Future<List<Artwork>> searchArtworks(String query, {int limit = 24}) =>
      onSearch(query);
}

const List<Artwork> testArtworks = [
  Artwork(
    id: 1,
    title: 'Early Morning, Tarpon Springs',
    artist: 'George Inness',
    date: '1892',
    imageId: 'image-one',
  ),
  Artwork(
    id: 2,
    title: 'The Scream',
    artist: 'Edvard Munch',
    date: '1895',
    imageId: 'image-two',
  ),
];
