import 'package:flutter/material.dart';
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

void main() {
  final room = defaultRooms.first;

  group('Hub Screen Widget Tests', () {
    testWidgets('Testing if every room has an orb', (tester) async {
      final vm = GalleryVM(FakeArticService((_) async => testArtworks));

      await tester.pumpWidget(createHubScreen(vm));

      for (final r in defaultRooms) {
        expect(find.text(r.title), findsOneWidget);
      }
    });

    testWidgets('Testing tapping an orb opens that room', (tester) async {
      final vm = GalleryVM(FakeArticService((_) async => testArtworks));
      await tester.pumpWidget(createHubScreen(vm));

      await tester.tap(find.text(room.title));
      // the orbs float forever so pump a fixed time instead of pumpAndSettle
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(RoomScreen), findsOneWidget);
      expect(vm.room, room);
    });
  });
}
