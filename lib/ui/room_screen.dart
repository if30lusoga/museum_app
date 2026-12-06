import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/gallery_vm.dart';

/// Placeholder room: still the plain list from Checkpoint 1.
/// Replaced by the draggable wall in the next checkpoint.
class RoomScreen extends StatelessWidget {
  final Room room;

  const RoomScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(room.title),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
      ),
      body: const _ArtworkList(),
    );
  }
}

class _ArtworkList extends StatelessWidget {
  const _ArtworkList();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GalleryVM>();

    if (vm.busy) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(vm.error!, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            FilledButton(onPressed: vm.retry, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (vm.isEmpty) {
      return const Center(child: Text('No artworks found in this room.'));
    }

    return ListView.separated(
      itemCount: vm.artworks.length,
      separatorBuilder: (_, _) => const Divider(height: 0),
      itemBuilder: (_, i) {
        final a = vm.artworks[i];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              a.imageUrl(width: 200),
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                width: 56,
                height: 56,
                child: Icon(Icons.image_not_supported),
              ),
            ),
          ),
          title: Text(a.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${a.artist} · ${a.date}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
