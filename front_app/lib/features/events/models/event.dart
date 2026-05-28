enum EventTone { purple, pink, yellow }

enum EventTag { active, soon, almostFull }

class Event {
  const Event({
    required this.id,
    required this.name,
    required this.venue,
    required this.startsAt,
    required this.capacity,
    required this.soldCount,
    required this.scannedToday,
    required this.validToday,
    required this.usedToday,
    required this.invalidToday,
  });

  final String id;
  final String name;
  final String venue;
  final DateTime startsAt;
  final int capacity;
  final int soldCount;
  final int scannedToday;
  final int validToday;
  final int usedToday;
  final int invalidToday;

  double get fillRatio => capacity > 0 ? soldCount / capacity : 0.0;

  String get time {
    final dt = startsAt.toLocal();
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  /// Consistent color derived from the event UUID so it doesn't change on re-fetch.
  EventTone get tone {
    final hash = id.codeUnits.fold(0, (sum, c) => sum + c);
    return EventTone.values[hash % EventTone.values.length];
  }

  EventTag get tag {
    if (fillRatio >= 0.90) return EventTag.almostFull;
    final now = DateTime.now();
    if (startsAt.isBefore(now) && now.difference(startsAt).inHours < 6) {
      return EventTag.active;
    }
    return EventTag.soon;
  }

  factory Event.fromJson(Map<String, dynamic> j) => Event(
    id: j['id'] as String,
    name: j['name'] as String,
    venue: j['venue'] as String,
    startsAt: DateTime.parse(j['startsAt'] as String),
    capacity: j['capacity'] as int,
    soldCount: j['soldCount'] as int,
    scannedToday: j['scannedToday'] as int,
    validToday: j['validToday'] as int,
    usedToday: j['usedToday'] as int,
    invalidToday: j['invalidToday'] as int,
  );
}
