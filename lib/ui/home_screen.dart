import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/gallery_vm.dart';

/// placeholder for set up
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Runs once, after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GalleryVM>().loadRoom(defaultRooms.first);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Museum')),
      body: const Column(
        children: [
          _RoomPicker(),
          Expanded(child: _ArtworkList()),
        ],
      ),
    );
  }
}

class _RoomPicker extends StatelessWidget {
  const _RoomPicker();

  @override
  Widget build(BuildContext context) {
    final selected = context.select<GalleryVM, Room?>((vm) => vm.room);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        children: [
          for (final r in defaultRooms)
            ChoiceChip(
              label: Text(r.title),
              selected: selected?.id == r.id,
              onSelected: (_) => context.read<GalleryVM>().loadRoom(r),
            ),
        ],
      ),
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
              errorBuilder: (_, _, _) =>
                  const SizedBox(width: 56, height: 56, child: Icon(Icons.image_not_supported)),
            ),
          ),
          title: Text(a.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('${a.artist} · ${a.date}', maxLines: 2, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}
