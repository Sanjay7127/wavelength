import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/constants/app_constants.dart';
import '../providers/player_provider.dart';

/// A real, working 5-band equalizer backed by just_audio's
/// [AndroidEqualizer] -- Android only, since there's no equivalent
/// platform API just_audio exposes for iOS/desktop.
class EqualizerScreen extends ConsumerWidget {
  const EqualizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final equalizer = ref.read(playerProvider.notifier).equalizer;
    final isAndroid = !kIsWeb && Platform.isAndroid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Equalizer'),
        actions: [
          if (isAndroid)
            StreamBuilder<bool>(
              stream: equalizer.enabledStream,
              initialData: equalizer.enabled,
              builder: (context, snapshot) => Switch(
                value: snapshot.data ?? false,
                onChanged: equalizer.setEnabled,
              ),
            ),
        ],
      ),
      body: !isAndroid
          ? const Padding(
              padding: EdgeInsets.all(AppConstants.spacingLg),
              child: Center(
                child: Text(
                  'The equalizer is currently only available on Android.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : FutureBuilder<AndroidEqualizerParameters>(
              future: equalizer.parameters,
              builder: (context, snapshot) {
                final parameters = snapshot.data;
                if (parameters == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final band in parameters.bands)
                        _BandSlider(band: band, parameters: parameters),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _BandSlider extends StatelessWidget {
  const _BandSlider({required this.band, required this.parameters});

  final AndroidEqualizerBand band;
  final AndroidEqualizerParameters parameters;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder<double>(
              stream: band.gainStream,
              initialData: band.gain,
              builder: (context, snapshot) => RotatedBox(
                quarterTurns: 3,
                child: Slider(
                  min: parameters.minDecibels,
                  max: parameters.maxDecibels,
                  value: (snapshot.data ?? 0).clamp(
                    parameters.minDecibels,
                    parameters.maxDecibels,
                  ),
                  onChanged: band.setGain,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            _frequencyLabel(band.centerFrequency),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }

  String _frequencyLabel(double hz) {
    if (hz >= 1000) return '${(hz / 1000).toStringAsFixed(hz % 1000 == 0 ? 0 : 1)}k';
    return hz.toStringAsFixed(0);
  }
}
