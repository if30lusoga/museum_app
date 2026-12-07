import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/gallery_vm.dart';
import 'artwork_screen.dart';
import 'status_views.dart';

// tile shapes cycle so the wall feels hand hung, not like a grid
const List<Size> _tileSizes = [
  Size(150, 190),
  Size(190, 150),
  Size(160, 160),
  Size(140, 200),
];

// every tile sits in a cell big enough for the largest shape plus a gap
const double _cellW = 190 + 28;
const double _cellH = 200 + 28;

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
      body: const _RoomBody(),
    );
  }
}

class _RoomBody extends StatelessWidget {
  const _RoomBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GalleryVM>();

    if (vm.busy) {
      return const LoadingView();
    }
    if (vm.error != null) {
      return MessageView(
        icon: Icons.wifi_off,
        message: vm.error!,
        action: FilledButton(onPressed: vm.retry, child: const Text('Retry')),
      );
    }
    if (vm.isEmpty) {
      return const MessageView(
        icon: Icons.image_search,
        message: 'No artworks found in this room.',
      );
    }
    if (vm.isEmpty) {
      return const Center(child: Text('No artworks found in this room.'));
    }

    return _Wall(artworks: vm.artworks);
  }
}

/// a wall you move around in: drag to pan, pinch to zoom
class _Wall extends StatefulWidget {
  final List<Artwork> artworks;

  const _Wall({required this.artworks});

  @override
  State<_Wall> createState() => _WallState();
}

class _WallState extends State<_Wall> with SingleTickerProviderStateMixin {
  final TransformationController _controller = TransformationController();
  bool _centered = false;

  // one slow loop moves every tile a few pixels, each on its own phase
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // respect the system reduce motion setting
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.artworks.length;
    final columns = math.max(1, math.sqrt(count).ceil());
    final rows = (count / columns).ceil();

    // odd columns hang half a cell lower
    final wallW = columns * _cellW;
    final wallH = rows * _cellH + _cellH / 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        // start with the middle of the wall on screen, once
        if (!_centered) {
          _centered = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final dx = (constraints.maxWidth - wallW) / 2;
            final dy = (constraints.maxHeight - wallH) / 2;
            _controller.value = Matrix4.translationValues(dx, dy, 0);
          });
        }

        return InteractiveViewer(
          transformationController: _controller,
          constrained: false,
          minScale: 0.5,
          maxScale: 2.5,
          boundaryMargin: const EdgeInsets.all(120),
          child: SizedBox(
            width: wallW,
            height: wallH,
            child: Stack(
              children: [
                for (var i = 0; i < count; i++)
                  _positioned(i, columns),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _positioned(int i, int columns) {
    final size = _tileSizes[i % _tileSizes.length];
    final col = i % columns;
    final row = i ~/ columns;
    final stagger = col.isOdd ? _cellH / 2 : 0.0;

    return Positioned(
      left: col * _cellW + (_cellW - size.width) / 2,
      top: row * _cellH + stagger + (_cellH - size.height) / 2,
      // only the transform changes each frame, the tile is painted once
      child: AnimatedBuilder(
        animation: _float,
        builder: (_, child) => Transform.translate(
          offset: Offset(
            0,
            math.sin(2 * math.pi * (_float.value + i * 0.137)) * 4,
          ),
          child: child,
        ),
        child: RepaintBoundary(
          child: _Tile(artwork: widget.artworks[i], size: size),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final Artwork artwork;
  final Size size;

  const _Tile({required this.artwork, required this.size});

  @override
  Widget build(BuildContext context) {
    void open() {
      final reduceMotion = MediaQuery.disableAnimationsOf(context);

      // fade only, so the hero carries the zoom and nothing slides in
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 450),
          reverseTransitionDuration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
          pageBuilder: (_, _, _) => ArtworkScreen(artwork: artwork),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
            child: child,
          ),
        ),
      );
    }

    void toggleSaved() {
      HapticFeedback.mediumImpact();
      context.read<GalleryVM>().toggleSaved(artwork);
    }

    // only this tile rebuilds when its saved state changes
    return Selector<GalleryVM, bool>(
      selector: (_, vm) => vm.isSaved(artwork.id),
      builder: (context, saved, _) {
        // Semantics onTap and onLongPress let a screen reader use both gestures
        return Semantics(
          button: true,
          label: '${artwork.title}, ${artwork.artist}',
          value: saved ? 'Saved' : null,
          hint: 'Long press to save',
          onTap: open,
          onLongPress: toggleSaved,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: open,
            onLongPress: toggleSaved,
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // shadow lives inside the hero so it leaves with the picture
                  Hero(
                    tag: 'artwork-${artwork.id}',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: ColoredBox(
                          color: const Color(0xFFF2F2F2),
                          child: Image.network(
                            artwork.imageUrl(width: 400),
                            fit: BoxFit.cover,
                            // fades in so images do not pop
                            frameBuilder: (_, child, frame, _) => AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOut,
                              child: child,
                            ),
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.image_not_supported),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (saved)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite,
                          size: 16,
                          color: Colors.redAccent,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
