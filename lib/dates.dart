/// [t] at midnight, local time.
DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

/// Midnight of the first day of the week of [d]. [startDay] is DateTime.monday..sunday.
DateTime startOfWeek(DateTime d, int startDay) => DateTime(d.year, d.month, d.day - (d.weekday - startDay + 7) % 7);
