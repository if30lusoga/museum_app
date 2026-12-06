class ArtworkColor {
  final int h;
  final int s;
  final int l;

  const ArtworkColor({required this.h, required this.s, required this.l});

  factory ArtworkColor.fromJson(Map<String, dynamic> json) => ArtworkColor(
        h: (json['h'] as num).toInt(),
        s: (json['s'] as num).toInt(),
        l: (json['l'] as num).toInt(),
      );
}

class Artwork {
  static const String _iiifBase = 'https://www.artic.edu/iiif/2';

  final int id;
  final String title;
  final String artist;
  final String date;
  final String imageId;
  final ArtworkColor? color;

  const Artwork({
    required this.id,
    required this.title,
    required this.artist,
    required this.date,
    required this.imageId,
    this.color,
  });

  factory Artwork.fromJson(Map<String, dynamic> json) => Artwork(
        id: (json['id'] as num).toInt(),
        title: (json['title'] as String?) ?? 'Untitled',
        artist: ((json['artist_display'] as String?) ?? 'Unknown artist')
            .replaceAll('\n', ', '),
        date: (json['date_display'] as String?) ?? '',
        imageId: json['image_id'] as String,
        color: json['color'] == null
            ? null
            : ArtworkColor.fromJson(json['color'] as Map<String, dynamic>),
      );

  /// 843 px standard web size.
  String imageUrl({int width = 843}) =>
      '$_iiifBase/$imageId/full/$width,/0/default.jpg';
}

/// themed section of the museum, defined by a search query
class Room {
  final String id;
  final String title;
  final String query;
  final int hue;

  const Room({
    required this.id,
    required this.title,
    required this.query,
    required this.hue,
  });
}

/// placeholder queries
const List<Room> defaultRooms = [
  Room(id: 'impressionism', title: 'Impressionism', query: 'impressionism', hue: 205),
  Room(id: 'japanese', title: 'Japanese Prints', query: 'japanese woodblock print', hue: 350),
  Room(id: 'abstract', title: 'Modern Abstract', query: 'abstract', hue: 45),
];