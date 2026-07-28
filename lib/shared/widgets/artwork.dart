import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

/// Album/song artwork with a consistent rounded, tinted placeholder when
/// no embedded art exists -- never a jarring broken-image icon.
class Artwork extends StatelessWidget {
  const Artwork({
    super.key,
    required this.id,
    this.type = ArtworkType.AUDIO,
    this.size = 48,
    this.radius = 10,
  });

  final int id;
  final ArtworkType type;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: QueryArtworkWidget(
        id: id,
        type: type,
        artworkWidth: size,
        artworkHeight: size,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.zero,
        nullArtworkWidget: Container(
          width: size,
          height: size,
          color: colorScheme.secondaryContainer,
          alignment: Alignment.center,
          child: Icon(
            type == ArtworkType.ALBUM ? Icons.album_rounded : Icons.music_note_rounded,
            size: size * 0.5,
            color: colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}
