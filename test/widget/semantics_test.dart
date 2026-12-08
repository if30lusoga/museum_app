import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_app/models.dart';
import 'package:museum_app/ui/hub_screen.dart';
import 'package:museum_app/ui/room_screen.dart';
import 'package:museum_app/viewmodels/gallery_vm.dart';
import 'package:provider/provider.dart';

import '../fake_artic_service.dart';

Widget createHubScreen(GalleryVM vm) => ChangeNotifierProvider<GalleryVM>.value(
  value: vm,
  child: const MaterialApp(
    home: HubScreen(),
  ),
);

Widget createRoomScreen(GalleryVM vm) => ChangeNotifierProvider<GalleryVM>.value(
  value: vm,
  child: MaterialApp(
    home: RoomScreen(room: defaultRooms.first),
  ),
);

void main() {
  final room = defaultRooms.first;

  group('Semantics Widget Tests', () {
    testWidgets('Testing if every orb has a screen reader label',
        (tester) async {
      final handle = tester.ensureSemantics();
      final vm = GalleryVM(FakeArticService((_) async => testArtworks));

      await tester.pumpWidget(createHubScreen(vm));

      for (final r in defaultRooms) {
        expect(find.bySemanticsLabel('Enter the ${r.title} room'),
            findsOneWidget);
      }
      handle.dispose();
    });

    testWidgets('Testing if an orb can be activated by a screen reader',
        (tester) async {
      final handle = tester.ensureSemantics();
      final vm = GalleryVM(FakeArticService((_) async => testArtworks));
      await tester.pumpWidget(createHubScreen(vm));

      final node = tester.getSemantics(
        find.bySemanticsLabel('Enter the ${room.title} room'),
      );

      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), true);
      handle.dispose();
    });

    testWidgets('Testing if a tile can be opened and saved by a screen reader',
        (tester) async {
      final handle = tester.ensureSemantics();
      final artwork = testArtworks.first;
      final vm = GalleryVM(FakeArticService((_) async => testArtworks));
      await tester.runAsync(() => vm.loadRoom(room));
      await tester.pumpWidget(createRoomScreen(vm));
      await tester.pump(const Duration(milliseconds: 100));

      final tile = find.bySemanticsLabel('${artwork.title}, ${artwork.artist}');
      final data = tester.getSemantics(tile).getSemanticsData();

      expect(data.hasAction(SemanticsAction.tap), true);
      expect(data.hasAction(SemanticsAction.longPress), true);
      handle.dispose();
    });

    testWidgets('Testing if a saved tile says it is saved', (tester) async {
      final handle = tester.ensureSemantics();
      final artwork = testArtworks.first;
      final vm = GalleryVM(FakeArticService((_) async => testArtworks));
      await tester.runAsync(() => vm.loadRoom(room));
      await tester.pumpWidget(createRoomScreen(vm));
      await tester.pump(const Duration(milliseconds: 100));
      final tile = find.bySemanticsLabel('${artwork.title}, ${artwork.artist}');

      expect(tester.getSemantics(tile).value, '');

      vm.toggleSaved(artwork);
      await tester.pump();

      expect(tester.getSemantics(tile).value, 'Saved');
      handle.dispose();
    });
  });
}
