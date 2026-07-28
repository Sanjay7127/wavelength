import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/artwork.dart';
import '../../../shared/widgets/state_views.dart';
import '../../player/providers/player_provider.dart';
import '../../settings/providers/theme_mode_provider.dart';
import '../providers/library_provider.dart';
import '../providers/playlists_provider.dart';
import '../widgets/create_playlist_sheet.dart';
import '../widgets/song_tile.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewMode = ref.watch(libraryViewModeProvider);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library'),
          actions: [
            IconButton(
              tooltip: viewMode == LibraryViewMode.list
                  ? 'Switch to grid view'
                  : 'Switch to list view',
              icon: Icon(
                viewMode == LibraryViewMode.list
                    ? Icons.grid_view_rounded
                    : Icons.view_list_rounded,
              ),
              onPressed: () =>
                  ref.read(libraryViewModeProvider.notifier).toggle(),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Songs'),
              Tab(text: 'Albums'),
              Tab(text: 'Artists'),
              Tab(text: 'Playlists'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _SongsTab(),
            _AlbumsTab(),
            _ArtistsTab(),
            _PlaylistsTab(),
          ],
        ),
      ),
    );
  }
}

class _SongsTab extends ConsumerWidget {
  const _SongsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(libraryProvider).songs;
    final viewMode = ref.watch(libraryViewModeProvider);
    if (songs.isEmpty) {
      return const EmptyStateView(
        icon: Icons.music_note_outlined,
        title: 'No songs found',
      );
    }

    if (viewMode == LibraryViewMode.grid) {
      return GridView.builder(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: AppConstants.spacingSm,
          crossAxisSpacing: AppConstants.spacingSm,
          childAspectRatio: 0.82,
        ),
        itemCount: songs.length,
        itemBuilder: (context, index) {
          final song = songs[index];
          return InkWell(
            borderRadius: BorderRadius.circular(AppConstants.cornerRadiusSm),
            onTap: () =>
                ref.read(playerProvider.notifier).playSingle(song, context: songs),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Artwork(
                    id: song.albumId ?? song.id,
                    size: 160,
                    radius: AppConstants.cornerRadiusSm,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
      );
    }

    return ListView.builder(
      itemCount: songs.length,
      itemBuilder: (context, index) =>
          SongTile(song: songs[index], queueContext: songs),
    );
  }
}

class _AlbumsTab extends ConsumerWidget {
  const _AlbumsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(libraryProvider).albums;
    if (albums.isEmpty) {
      return const EmptyStateView(
        icon: Icons.album_outlined,
        title: 'No albums found',
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppConstants.spacingMd,
        crossAxisSpacing: AppConstants.spacingMd,
        childAspectRatio: 0.78,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return InkWell(
          borderRadius: BorderRadius.circular(AppConstants.cornerRadiusMd),
          onTap: () => context.push('/album/${album.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Artwork(
                  id: album.id,
                  type: ArtworkType.ALBUM,
                  size: 200,
                  radius: AppConstants.cornerRadiusMd,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                album.album,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                album.artist ?? 'Unknown artist',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArtistsTab extends ConsumerWidget {
  const _ArtistsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artists = ref.watch(libraryProvider).artists;
    if (artists.isEmpty) {
      return const EmptyStateView(
        icon: Icons.person_outline_rounded,
        title: 'No artists found',
      );
    }
    return ListView.builder(
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        return ListTile(
          leading: CircleAvatar(
            child: Icon(Icons.person_rounded,
                color: Theme.of(context).colorScheme.onSecondaryContainer),
          ),
          title: Text(artist.artist),
          subtitle: Text(formatSongCount(artist.numberOfTracks ?? 0)),
          onTap: () => context.push('/artist/${artist.id}'),
        );
      },
    );
  }
}

class _PlaylistsTab extends ConsumerWidget {
  const _PlaylistsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final name = await showCreatePlaylistDialog(context);
          if (name != null && name.isNotEmpty) {
            await ref.read(playlistsProvider.notifier).create(name);
          }
        },
        child: const Icon(Icons.add_rounded),
      ),
      body: playlistsAsync.when(
        data: (playlists) => playlists.isEmpty
            ? const EmptyStateView(
                icon: Icons.playlist_add_outlined,
                title: 'No playlists yet',
                message: 'Tap + to create your first playlist.',
              )
            : ListView.builder(
                itemCount: playlists.length,
                itemBuilder: (context, index) {
                  final playlist = playlists[index];
                  return ListTile(
                    leading: const Icon(Icons.queue_music_rounded),
                    title: Text(playlist.name),
                    subtitle: Text(formatSongCount(playlist.songCount)),
                    onTap: () => context.push('/playlist/${playlist.id}'),
                  );
                },
              ),
        loading: () => const LoadingStateView(),
        error: (e, _) => ErrorStateView(message: 'Could not load playlists: $e'),
      ),
    );
  }
}
