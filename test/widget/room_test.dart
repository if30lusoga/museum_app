import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:museum_app/models.dart';
import 'package:museum_app/ui/room_screen.dart';
import 'package:museum_app/viewmodels/gallery_vm.dart';
import 'package:provider/provider.dart';

import '../fake_artic_service.dart';

Widget createRoomScreen(GalleryVM vm) => ChangeNotifierProvider<GalleryVM>.value(
  value: vm,
  child: MaterialApp(
    home: RoomScreen(room: defaultRooms.first),
  ),
);

void main() {
  final room = defaultRooms.first;

  group('Room Screen Widget Tests', () {
    testWidgets('Testing if a spinner shows while loading', (tester) async {
      final pending = Completer<List<Artwork>>();
      final vm = GalleryVM(FakeArticService((_) => pending.future));
      unawaited(vm.loadRoom(room));

      await tester.pumpWidget(createRoomScreen(vm));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Testing if the error message and Retry show up',
        (tester) async {
      final vm = GalleryVM(FakeArticService((_) async => throw Exception('x')));
      // runAsync lets the fake service finish before the widget is built
      await tester.runAsync(() => vm.loadRoom(room));

      await tester.pumpWidget(createRoomScreen(vm));

      expect(find.textContaining('Could not load'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('Testing Retry loads the artworks', (tester) async {
      var calls = 0;
      final vm = GalleryVM(FakeArticService((_) async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return testArtworks;
      }));
      await tester.runAsync(() => vm.loadRoom(room));
      await tester.pumpWidget(createRoomScreen(vm));

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Retry'), findsNothing);
      expect(find.byType(Hero), findsNWidgets(testArtworks.length));
    });

    testWidgets('Testing if the empty message shows up', (tester) async {
      final vm = GalleryVM(FakeArticService((_) async => <Artwork>[]));
      await tester.runAsync(() => vm.loadRoom(room));

      await tester.pumpWidget(createRoomScreen(vm));

      expect(find.text('No artworks found in this room.'), findsOneWidget);
    });

    testWidgets('Testing if every artwork gets a tile', (tester) async {
      final vm = GalleryVM(FakeArticService((_) async => testArtworks));
      await tester.runAsync(() => vm.loadRoom(room));

      await tester.pumpWidget(createRoomScreen(vm));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(Hero), findsNWidgets(testArtworks.length));
    });
  });
}
