import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/playlist.dart';
import '../../../shared/widgets/state_views.dart';
import '../../player/providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../providers/playlists_provider.dart';
import '../widgets/create_playlist_sheet.dart';
import '../widgets/song_tile.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final int playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songIdsAsync = ref.watch(playlistSongIdsProvider(playlistId));
    final playlistsAsync = ref.watch(playlistsProvider);
    Playlist? playlist;
    for (final p in playlistsAsync.value ?? const <Playlist>[]) {
      if (p.id == playlistId) {
        playlist = p;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist?.name ?? 'Playlist'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'rename' && playlist != null) {
                final name = await showCreatePlaylistDialog(
                  context,
                  title: 'Rename playlist',
                  initialValue: playlist.name,
                );
                if (name != null && name.isNotEmpty) {
                  await ref
                      .read(playlistsProvider.notifier)
                      .rename(playlistId, name);
                }
              } else if (value == 'delete') {
                await ref.read(playlistsProvider.notifier).delete(playlistId);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'rename', child: Text('Rename')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: songIdsAsync.when(
        data: (songIds) {
          final songsById = {
            for (final s in ref.watch(libraryProvider).songs) s.id: s,
          };
          final songs = <SongModel>[
            for (final id in songIds)
              if (songsById[id] != null) songsById[id]!,
          ];

          if (songs.isEmpty) {
            return const EmptyStateView(
              icon: Icons.playlist_add_outlined,
              title: 'This playlist is empty',
              message: 'Add songs from Library or Search using the ⋮ menu.',
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: () =>
                        ref.read(playerProvider.notifier).playQueue(songs),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play'),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: songs.length,
                  itemBuilder: (context, index) => Dismissible(
                    key: ValueKey(songs[index].id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Theme.of(context).colorScheme.errorContainer,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingMd,
                      ),
                      child: const Icon(Icons.delete_outline_rounded),
                    ),
                    onDismissed: (_) => ref
                        .read(playlistsProvider.notifier)
                        .removeSong(playlistId, songs[index].id),
                    child: SongTile(
                      song: songs[index],
                      queueContext: songs,
                      trailingIndex: index,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const LoadingStateView(),
        error: (e, _) => ErrorStateView(message: 'Could not load playlist: $e'),
      ),
    );
  }
}
