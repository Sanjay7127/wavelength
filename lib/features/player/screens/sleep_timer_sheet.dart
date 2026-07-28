import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../providers/sleep_timer_provider.dart';

Future<void> showSleepTimerSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    builder: (context) => const _SleepTimerSheet(),
  );
}

const _presets = [
  Duration(minutes: 15),
  Duration(minutes: 30),
  Duration(minutes: 45),
  Duration(minutes: 60),
];

class _SleepTimerSheet extends ConsumerWidget {
  const _SleepTimerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(sleepTimerProvider);
    final notifier = ref.read(sleepTimerProvider.notifier);
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sleep timer', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppConstants.spacingMd),
            if (timerState.isActive)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                child: Row(
                  children: [
                    Icon(Icons.bedtime_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: AppConstants.spacingSm),
                    Text(
                      timerState.finishAtEndOfTrack
                          ? 'Stopping at the end of this track'
                          : 'Stopping in ${formatDuration(timerState.remaining!)}',
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: notifier.cancel,
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
            Wrap(
              spacing: AppConstants.spacingSm,
              children: [
                for (final preset in _presets)
                  ChoiceChip(
                    label: Text('${preset.inMinutes} min'),
                    selected: false,
                    onSelected: (_) {
                      notifier.start(preset);
                      Navigator.of(context).pop();
                    },
                  ),
                ChoiceChip(
                  label: const Text('End of track'),
                  selected: false,
                  onSelected: (_) {
                    notifier.finishAtEndOfTrack();
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
