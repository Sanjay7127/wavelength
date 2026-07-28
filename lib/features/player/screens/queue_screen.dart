import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/song_extensions.dart';
import '../../../shared/widgets/artwork.dart';
import '../../../shared/widgets/state_views.dart';
import '../providers/player_provider.dart';

class QueueScreen extends ConsumerWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerProvider);
    final notifier = ref.read(playerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text('Queue · ${playerState.queue.length} songs')),
      body: playerState.queue.isEmpty
          ? const EmptyStateView(
              icon: Icons.queue_music_outlined,
              title: 'Queue is empty',
            )
          : ReorderableListView.builder(
              itemCount: playerState.queue.length,
              onReorderItem: notifier.moveInQueue,
              itemBuilder: (context, index) {
                final song = playerState.queue[index];
                final isCurrent = index == playerState.currentIndex;
                return Dismissible(
                  key: ValueKey('${song.id}-$index'),
                  onDismissed: (_) => notifier.removeFromQueue(index),
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                  ),
                  child: ListTile(
                    tileColor: isCurrent
                        ? Theme.of(context).colorScheme.secondaryContainer
                              .withValues(alpha: 0.4)
                        : null,
                    leading: Artwork(id: song.albumId ?? song.id, size: 44),
                    title: Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      song.displayArtist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(formatDuration(song.durationOrZero)),
                    onTap: () => notifier.jumpToQueueIndex(index),
                  ),
                );
              },
            ),
    );
  }
}
