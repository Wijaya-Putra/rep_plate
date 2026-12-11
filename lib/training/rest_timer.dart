import '../review/clock.dart';

/// Shows the "rest is over" notification. The real one uses the Android alarm service,
/// so it fires with the screen off. Tests replace it with a fake.
abstract interface class RestNotifier {
  Future<void> schedule(DateTime at);
  Future<void> cancel();
}

class NoRestNotifier implements RestNotifier {
  const NoRestNotifier();
  @override
  Future<void> schedule(DateTime at) async {}
  @override
  Future<void> cancel() async {}
}

/// Rest timer. Ticking a Set starts it. The chosen duration lives for the app session only
/// (shortcut: not saved, add a setting row if the user wants it to persist).
class RestTimer {
  RestTimer(this._notifier, this._changed, this._clock);

  final RestNotifier _notifier;
  final void Function() _changed;
  final Clock _clock;

  Duration duration = const Duration(seconds: 90);
  DateTime? _endsAt;

  /// Time left, zero when time is up, null when no timer runs.
  Duration? get remaining {
    final end = _endsAt;
    if (end == null) return null;
    final left = end.difference(_clock.now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> start() => _set(_clock.now().add(duration));

  /// Changes the duration of later timers. A timer that runs restarts with the new duration.
  Future<void> setDuration(Duration d) async {
    duration = d;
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
    await _notifier.schedule(end);
    _changed();
  }
}
