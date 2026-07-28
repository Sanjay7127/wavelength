import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/constants/app_constants.dart';
import '../providers/playlists_provider.dart';
import 'create_playlist_sheet.dart';

Future<void> showAddToPlaylistSheet(BuildContext context, SongModel song) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => _AddToPlaylistSheet(song: song),
  );
}

class _AddToPlaylistSheet extends ConsumerWidget {
  const _AddToPlaylistSheet({required this.song});

  final SongModel song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: AppConstants.spacingSm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              child: Text(
                'Add "${song.title}" to playlist',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add_rounded),
              title: const Text('New playlist'),
              onTap: () async {
                Navigator.of(context).pop();
                final name = await showCreatePlaylistDialog(context);
                if (name == null || name.isEmpty) return;
                final notifier = ref.read(playlistsProvider.notifier);
                await notifier.create(name);
                final playlists = ref.read(playlistsProvider).value ?? [];
                if (playlists.isNotEmpty) {
                  await notifier.addSong(playlists.first.id, song.id);
                }
              },
            ),
            const Divider(height: 1),
            Flexible(
              child: playlistsAsync.when(
                data: (playlists) => ListView.builder(
                  shrinkWrap: true,
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    return ListTile(
                      leading: const Icon(Icons.playlist_play_rounded),
                      title: Text(playlist.name),
                      onTap: () {
                        ref
                            .read(playlistsProvider.notifier)
                            .addSong(playlist.id, song.id);
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added to ${playlist.name}')),
                        );
                      },
                    );
                  },
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppConstants.spacingLg),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: Text('Could not load playlists: $e'),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
          ],
        ),
      ),
    );
  }
}
