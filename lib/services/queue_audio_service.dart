import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class QueueAudioService {
  QueueAudioService();

  final AudioPlayer _player = AudioPlayer();
  bool enabled = true;
  bool _disposed = false;

  Future<void> _playAsset(String fileName, Duration fallbackWait) async {
    if (!enabled || _disposed) return;
    try {
      await _player.stop();
      final completer = Completer<void>();
      StreamSubscription<void>? sub;
      sub = _player.onPlayerComplete.listen((_) {
        if (!completer.isCompleted) completer.complete();
      });

      await _player.play(AssetSource('audio/$fileName'));

      await completer.future.timeout(
        fallbackWait + const Duration(seconds: 2),
        onTimeout: () {},
      );
      await sub.cancel();
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<void> announceNumber(String rawNumber) async {
    if (!enabled || _disposed) return;

    final digitsOnly = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return;

    await _playAsset('Airport_Bell.mp3', const Duration(milliseconds: 2200));
    await _playAsset('panggilannomorantrian.mp3', const Duration(milliseconds: 2800));

    for (final digit in digitsOnly.split('')) {
      await _playAsset('$digit.mp3', const Duration(milliseconds: 1400));
    }

    await _playAsset('difarmasi.mp3', const Duration(milliseconds: 2200));
  }

  Future<void> testBell() async {
    if (!enabled || _disposed) return;
    await _playAsset('Airport_Bell.mp3', const Duration(milliseconds: 2200));
  }

  Future<void> dispose() async {
    _disposed = true;
    await _player.dispose();
  }
}
