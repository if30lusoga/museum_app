import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/gallery_vm.dart';
import 'room_screen.dart';

/// Where each orb sits, as a fraction of the hub area (x, y).
const List<Offset> _orbCenters = [
  Offset(0.30, 0.26),
  Offset(0.70, 0.50),
  Offset(0.34, 0.76),
];

/// White, airy hub: one softly floating orb per room.
class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen>
    with SingleTickerProviderStateMixin {
  // One slow loop drives the drift of every orb.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "reduce motion" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  /// Gentle figure-eight offset. Whole-number cycles per loop, so no jump
  /// when the controller repeats.
  Offset _offsetFor(int i) {
    final t = _drift.value + i / defaultRooms.length;
    return Offset(
      math.sin(2 * math.pi * t) * 8,
      math.cos(2 * math.pi * 2 * t) * 12,
    );
  }

  void _enterRoom(Room room, Offset orbCenter) {
    context.read<GalleryVM>().loadRoom(room);

    // Zoom grows out of the tapped orb.
    final size = MediaQuery.sizeOf(context);
    final alignment = Alignment(
      (orbCenter.dx / size.width) * 2 - 1,
      (orbCenter.dy / size.height) * 2 - 1,
    );
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 450),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 350),
        pageBuilder: (_, _, _) => RoomScreen(room: room),
        transitionsBuilder: (_, animation, _, child) {
          final scale = animation.drive(
            Tween<double>(begin: 0.15, end: 1.0)
                .chain(CurveTween(curve: Curves.easeInOutCubic)),
          );
          final fade = animation.drive(CurveTween(curve: Curves.easeOut));
          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: scale,
              alignment: alignment,
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Museum',
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w200,
                          letterSpacing: 1,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose a room to step into',
                      style: textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final d = (math.min(w, h) * 0.38).clamp(130.0, 220.0).toDouble();

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var i = 0; i < defaultRooms.length; i++)
                        Positioned(
                          left: _orbCenters[i % _orbCenters.length].dx * w - d / 2,
                          top: _orbCenters[i % _orbCenters.length].dy * h - d / 2,
                          // Only the transform rebuilds each frame; the orb
                          // itself is passed in as a fixed child.
                          child: AnimatedBuilder(
                            animation: _drift,
                            builder: (_, child) => Transform.translate(
                              offset: _offsetFor(i),
                              child: child,
                            ),
                            child: _RoomOrb(
                              room: defaultRooms[i],
                              diameter: d,
                              onEnter: _enterRoom,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomOrb extends StatelessWidget {
  final Room room;
  final double diameter;
  final void Function(Room room, Offset globalCenter) onEnter;

  const _RoomOrb({
    required this.room,
    required this.diameter,
    required this.onEnter,
  });

  @override
  Widget build(BuildContext context) {
    final hue = room.hue.toDouble();
    final base = HSLColor.fromAHSL(1, hue, 0.45, 0.80).toColor();
    final light = HSLColor.fromAHSL(1, hue, 0.60, 0.95).toColor();

    void activate() {
      final box = context.findRenderObject() as RenderBox;
      final center = box.localToGlobal(box.size.center(Offset.zero));
      onEnter(room, center);
    }

    // Semantics onTap lets TalkBack / VoiceOver activate the orb.
    // GestureDetector handles normal touch.
    return Semantics(
      button: true,
      label: 'Enter the ${room.title} room',
      onTap: activate,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: activate,
        child: Container(
          width: diameter,
          height: diameter,
          alignment: Alignment.center,
          padding: EdgeInsets.all(diameter * 0.14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.4),
              colors: [light, base],
            ),
            boxShadow: [
              BoxShadow(
                color: base.withValues(alpha: 0.45),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          // scaleDown keeps long titles inside the circle at large text sizes.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              room.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w300,
                    letterSpacing: 0.5,
                    color: Colors.black87,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
