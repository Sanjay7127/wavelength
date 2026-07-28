import 'package:flutter_test/flutter_test.dart';
import 'package:wavelength/core/utils/formatters.dart';

void main() {
  group('formatDuration', () {
    test('formats sub-minute durations', () {
      expect(formatDuration(const Duration(seconds: 5)), '0:05');
    });

    test('formats minutes and seconds', () {
      expect(formatDuration(const Duration(minutes: 3, seconds: 7)), '3:07');
    });

    test('formats hour-long durations', () {
      expect(
        formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });

    test('clamps negative durations to zero', () {
      expect(formatDuration(const Duration(seconds: -5)), '0:00');
    });
  });

  group('formatSongCount', () {
    test('uses singular for exactly one', () {
      expect(formatSongCount(1), '1 song');
    });

    test('uses plural for zero and many', () {
      expect(formatSongCount(0), '0 songs');
      expect(formatSongCount(42), '42 songs');
    });
  });

  group('formatRelativeTime', () {
    test('reports just now for very recent timestamps', () {
      final now = DateTime.now();
      expect(formatRelativeTime(now), 'Just now');
    });

    test('reports minutes ago', () {
      final time = DateTime.now().subtract(const Duration(minutes: 5));
      expect(formatRelativeTime(time), '5m ago');
    });

    test('reports days ago', () {
      final time = DateTime.now().subtract(const Duration(days: 2));
      expect(formatRelativeTime(time), '2d ago');
    });
  });
}
