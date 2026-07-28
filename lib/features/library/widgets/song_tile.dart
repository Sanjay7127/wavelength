import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/song_extensions.dart';
import '../../../shared/widgets/artwork.dart';
import '../../player/providers/player_provider.dart';
import '../providers/favorites_provider.dart';
import 'add_to_playlist_sheet.dart';

/// The single row representation of a song, used across Home, Library,
/// Search, Album/Artist/Playlist detail, and the queue sheet.
class SongTile extends ConsumerWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.queueContext,
    this.trailingIndex,
    this.selected = false,
    this.onTapOverride,
  });

  final SongModel song;

  /// The full list this song belongs to, so tapping it starts playback
  /// with the surrounding tracks queued (e.g. the whole album).
  final List<SongModel> queueContext;

  final int? trailingIndex;
  final bool selected;
  final VoidCallback? onTapOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(
      favoritesProvider.select((ids) => ids.contains(song.id)),
    );
    final theme = Theme.of(context);

    return ListTile(
      selected: selected,
      selectedTileColor: theme.colorScheme.secondaryContainer.withValues(
        alpha: 0.4,
      ),
      leading: trailingIndex != null
          ? SizedBox(
              width: 44,
              child: Text(
                '${trailingIndex! + 1}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            )
          : Artwork(id: song.albumId ?? song.id, size: 48),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge,
      ),
      subtitle: Text(
        song.displayArtist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatDuration(song.durationOrZero),
            style: theme.textTheme.bodySmall,
          ),
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFavorite ? theme.colorScheme.primary : null,
            ),
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(song.id),
          ),
          PopupMenuButton<_SongAction>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (action) => _handleAction(context, ref, action),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _SongAction.playNext,
                child: ListTile(
                  leading: Icon(Icons.playlist_play_rounded),
                  title: Text('Play next'),
                ),
              ),
              PopupMenuItem(
                value: _SongAction.addToQueue,
                child: ListTile(
                  leading: Icon(Icons.queue_music_rounded),
                  title: Text('Add to queue'),
                ),
              ),
              PopupMenuItem(
                value: _SongAction.addToPlaylist,
                child: ListTile(
                  leading: Icon(Icons.playlist_add_rounded),
                  title: Text('Add to playlist'),
                ),
              ),
            ],
          ),
        ],
      ),
      onTap:
          onTapOverride ??
          () => ref
              .read(playerProvider.notifier)
              .playSingle(song, context: queueContext),
    );
  }

  void _handleAction(BuildContext context, WidgetRef ref, _SongAction action) {
    switch (action) {
      case _SongAction.playNext:
        ref.read(playerProvider.notifier).playNext(song);
      case _SongAction.addToQueue:
        ref.read(playerProvider.notifier).addToQueueEnd(song);
      case _SongAction.addToPlaylist:
        showAddToPlaylistSheet(context, song);
    }
  }
}

enum _SongAction { playNext, addToQueue, addToPlaylist }
