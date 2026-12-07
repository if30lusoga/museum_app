import 'package:flutter_test/flutter_test.dart';
import 'package:museum_app/models.dart';
import 'package:museum_app/viewmodels/gallery_vm.dart';

import '../fake_artic_service.dart';

void main() {
  final room = defaultRooms.first;

  GalleryVM createVM(Future<List<Artwork>> Function(String query) onSearch) {
    return GalleryVM(FakeArticService(onSearch));
  }

  group('Testing GalleryVM', () {
    test('Testing initial state is idle', () {
      final vm = createVM((_) async => testArtworks);

      expect(vm.busy, false);
      expect(vm.error, isNull);
      expect(vm.room, isNull);
      expect(vm.artworks, isEmpty);
      expect(vm.isEmpty, false);
    });

    test('Testing loadRoom stores the artworks', () async {
      final vm = createVM((_) async => testArtworks);

      await vm.loadRoom(room);

      expect(vm.room, room);
      expect(vm.busy, false);
      expect(vm.error, isNull);
      expect(vm.artworks.length, testArtworks.length);
      expect(vm.isEmpty, false);
    });

    test('Testing loadRoom sends the room query', () async {
      String? seen;
      final vm = createVM((query) async {
        seen = query;
        return testArtworks;
      });

      await vm.loadRoom(room);

      expect(seen, room.query);
    });

    test('Testing loadRoom reports an error', () async {
      final vm = createVM((_) async => throw Exception('offline'));

      await vm.loadRoom(room);

      expect(vm.busy, false);
      expect(vm.error, isNotNull);
      expect(vm.artworks, isEmpty);
    });

    test('Testing an empty result is empty, not an error', () async {
      final vm = createVM((_) async => <Artwork>[]);

      await vm.loadRoom(room);

      expect(vm.isEmpty, true);
      expect(vm.error, isNull);
    });

    test('Testing listeners are notified at start and end', () async {
      final vm = createVM((_) async => testArtworks);
      var calls = 0;
      vm.addListener(() => calls++);

      await vm.loadRoom(room);

      expect(calls, 2);
    });

    test('Testing toggleSaved adds and removes an artwork', () {
      final vm = createVM((_) async => testArtworks);
      final artwork = testArtworks.first;

      vm.toggleSaved(artwork);
      expect(vm.isSaved(artwork.id), true);

      vm.toggleSaved(artwork);
      expect(vm.isSaved(artwork.id), false);
    });

    test('Testing exposed state cannot be changed', () async {
      final vm = createVM((_) async => testArtworks);
      await vm.loadRoom(room);
      vm.toggleSaved(testArtworks.first);

      expect(() => vm.artworks.add(testArtworks.first),
          throwsUnsupportedError);
      expect(() => vm.savedIds.add(99), throwsUnsupportedError);
    });
  });
}
