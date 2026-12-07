import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/gallery_vm.dart';

/// the artwork floats over a blurred, tinted copy of itself
class ArtworkScreen extends StatefulWidget {
  final Artwork artwork;

  const ArtworkScreen({super.key, required this.artwork});

  @override
  State<ArtworkScreen> createState() => _ArtworkScreenState();
}

class _ArtworkScreenState extends State<ArtworkScreen>
    with SingleTickerProviderStateMixin {
  // one slow loop for the floating motion
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  // width / height of the artwork, so the shadow hugs the picture
  double? _aspect;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(_onImage);

  void _onImage(ImageInfo info, bool synchronousCall) {
    _aspect = info.image.width / info.image.height;
    // a cached image arrives during build, so only rebuild when it is late
    if (!synchronousCall && mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // the wall already loaded this thumbnail, so this is usually instant
    if (_stream == null) {
      _stream = NetworkImage(widget.artwork.imageUrl(width: 400))
          .resolve(createLocalImageConfiguration(context));
      _stream!.addListener(_listener);
    }

    // respect the system reduce motion setting
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _float.dispose();
    super.dispose();
  }

  /// the api color as a flutter color, white when the artwork has none
  Color _tint() {
    final c = widget.artwork.color;
    if (c == null) return Colors.white;
    return HSLColor.fromAHSL(1, c.h.toDouble(), c.s / 100, c.l / 100)
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final artwork = widget.artwork;
    final textTheme = Theme.of(context).textTheme;
    final maxPanelHeight = MediaQuery.sizeOf(context).height * 0.4;
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: Colors.white.withValues(alpha: 0.85),
    );

    return Scaffold(
      body: Stack(
        children: [
          // blurred copy fills the screen, scaled up so the edges stay soft
          Positioned.fill(
            child: ExcludeSemantics(
              child: ClipRect(
                child: Transform.scale(
                  scale: 1.3,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                    child: Image.network(
                      artwork.imageUrl(width: 400),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // white wash keeps it airy, the tint adds the artwork's color
          Positioned.fill(
            child: ColoredBox(color: Colors.white.withValues(alpha: 0.45)),
          ),
          Positioned.fill(
            child: ColoredBox(color: _tint().withValues(alpha: 0.2)),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        style: buttonStyle,
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      Selector<GalleryVM, bool>(
                        selector: (_, vm) => vm.isSaved(artwork.id),
                        builder: (context, saved, _) => IconButton(
                          tooltip: saved ? 'Remove from saved' : 'Save',
                          style: buttonStyle,
                          icon: Icon(
                            saved ? Icons.favorite : Icons.favorite_border,
                            color: saved ? Colors.redAccent : null,
                          ),
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            context.read<GalleryVM>().toggleSaved(artwork);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: Semantics(
                      image: true,
                      label: 'Image of ${artwork.title}',
                      excludeSemantics: true,
                      child: AnimatedBuilder(
                        animation: _float,
                        builder: (_, child) => Transform.translate(
                          offset: Offset(
                            0,
                            math.sin(2 * math.pi * _float.value) * 6,
                          ),
                          child: child,
                        ),
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: _aspect ?? 1.0,
                            child: Hero(
                              tag: 'artwork-${artwork.id}',
                              child: DecoratedBox(
                                // soft shadow so the piece looks lifted off the wall
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 40,
                                      offset: const Offset(0, 24),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // already loaded on the wall, so it shows right away
                                    Image.network(
                                      artwork.imageUrl(width: 400),
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.image_not_supported,
                                        size: 48,
                                      ),
                                    ),
                                    // sharp version fades in over it when it arrives
                                    Image.network(
                                      artwork.imageUrl(),
                                      fit: BoxFit.contain,
                                      frameBuilder: (_, child, frame, _) =>
                                          AnimatedOpacity(
                                        opacity: frame == null ? 0 : 1,
                                        duration: const Duration(milliseconds: 400),
                                        curve: Curves.easeOut,
                                        child: child,
                                      ),
                                      errorBuilder: (_, _, _) =>
                                          const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxPanelHeight),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    // scrolls instead of overflowing at large text sizes
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: MergeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              artwork.title,
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w300,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              artwork.artist,
                              style: textTheme.bodyLarge?.copyWith(
                                color: Colors.grey.shade800,
                              ),
                            ),
                            if (artwork.date.isNotEmpty)
                              Text(
                                artwork.date,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey.shade800,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
