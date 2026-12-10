/// The current time. Tests replace it with a fake (spec #25, Testing Decisions).
abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();
  @override
  DateTime now() => DateTime.now();
}
