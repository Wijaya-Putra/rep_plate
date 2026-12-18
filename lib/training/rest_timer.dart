import '../review/clock.dart';
import '../settings.dart';

/// The rest times that the user can pick. Zero is "Off".
const restOptions = [
  Duration.zero, Duration(seconds: 30), Duration(seconds: 60), Duration(seconds: 90), //
  Duration(seconds: 120), Duration(seconds: 150), Duration(seconds: 180), Duration(seconds: 300),
];

/// Shows the "rest is over" notification. The real one uses the Android alarm service,
/// so it fires with the screen off. Tests replace it with a fake.
abstract interface class RestNotifier {
  Future<void> schedule(DateTime at, {required RestEndAlert alert});
  Future<void> cancel();
}

class NoRestNotifier implements RestNotifier {
  const NoRestNotifier();
  @override
  Future<void> schedule(DateTime at, {required RestEndAlert alert}) async {}
  @override
  Future<void> cancel() async {}
}

/// Rest timer. Ticking a Set starts it with the default rest time from the settings.
class RestTimer {
  RestTimer(this._notifier, this._changed, this._clock, this._settings);

  final RestNotifier _notifier;
  final void Function() _changed;
  final Clock _clock;
  final Settings _settings;

  /// Full length of the latest timer.
  Duration duration = const Duration(seconds: 90);
  DateTime? _endsAt;

  /// Time left, null when no timer runs. The timer clears itself at 0:00.
  Duration? get remaining {
    final end = _endsAt;
    if (end == null) return null;
    final left = end.difference(_clock.now());
    if (left > Duration.zero) return left;
    _endsAt = null;
    return null;
  }

  /// [exerciseRest] is the rest time of the Exercise; null uses the default.
  Future<void> start([Duration? exerciseRest]) async {
    final rest = exerciseRest ?? (await _settings.read()).defaultRest;
    if (rest == Duration.zero) return skip();
    duration = rest;
    await _set(_clock.now().add(rest));
  }

  Future<void> extend(Duration by) => _set((_endsAt ?? _clock.now()).add(by));

  Future<void> skip() async {
    _endsAt = null;
    await _notifier.cancel();
    _changed();
  }

  Future<void> _set(DateTime end) async {
    _endsAt = end;
    await _notifier.schedule(end, alert: (await _settings.read()).restEndAlert);
    _changed();
  }
}
