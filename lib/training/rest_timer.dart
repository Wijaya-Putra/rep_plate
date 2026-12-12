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
  Future<void> schedule(DateTime at, {required bool vibrate});
  Future<void> cancel();
}

class NoRestNotifier implements RestNotifier {
  const NoRestNotifier();
  @override
  Future<void> schedule(DateTime at, {required bool vibrate}) async {}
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

  /// Time left, zero when time is up, null when no timer runs.
  Duration? get remaining {
    final end = _endsAt;
    if (end == null) return null;
    final left = end.difference(_clock.now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> start() async {
    final rest = (await _settings.read()).defaultRest;
    if (rest == Duration.zero) return skip();
    duration = rest;
    await _set(_clock.now().add(rest));
  }

  /// Changes the default rest time. A timer that runs restarts with the new duration.
  Future<void> setDuration(Duration d) async {
    await _settings.save(defaultRest: d);
    if (_endsAt != null) await start();
  }

  Future<void> extend(Duration by) => _set((_endsAt ?? _clock.now()).add(by));

  Future<void> skip() async {
    _endsAt = null;
    await _notifier.cancel();
    _changed();
  }

  Future<void> _set(DateTime end) async {
    _endsAt = end;
    await _notifier.schedule(end, vibrate: (await _settings.read()).vibrateOnRestEnd);
    _changed();
  }
}
