/// "14:20" for 14 hours and 20 minutes.
String fastingText(Duration d) =>
    '${d.inHours}:${'${d.inMinutes % 60}'.padLeft(2, '0')}';

/// "12:00" for minutes after midnight.
String clockText(int minute) =>
    '${'${minute ~/ 60 % 24}'.padLeft(2, '0')}:${'${minute % 60}'.padLeft(2, '0')}';
