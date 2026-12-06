import 'package:flutter/material.dart';

import '../models.dart';

/// plain version for now
class ArtworkScreen extends StatelessWidget {
  final Artwork artwork;

  const ArtworkScreen({super.key, required this.artwork});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
      ),
      // a list so large text sizes scroll instead of overflowing
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SizedBox(
            height: height * 0.5,
            child: Hero(
              tag: 'artwork-${artwork.id}',
              child: Image.network(artwork.imageUrl(), fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            artwork.title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${artwork.artist}\n${artwork.date}',
            style: textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}