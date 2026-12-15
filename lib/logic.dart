/// Date grouping and formatting. Pure functions, testable without a phone.
library;

class Month<T> {
  Month(this.year, this.month, this.items);
  final int year;
  final int month;
  final List<T> items;
}

/// Months from newest to oldest, each in chronological order.
List<Month<T>> groupByMonth<T>(Iterable<T> all, DateTime Function(T) date) {
  final map = <int, List<T>>{};
  for (final item in all) {
    final d = date(item);
    map.putIfAbsent(d.year * 12 + d.month - 1, () => []).add(item);
  }
  final keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final k in keys)
      Month(
        k ~/ 12,
        k % 12 + 1,
        map[k]!..sort((a, b) => date(a).compareTo(date(b))),
      ),
  ];
}

/// Same day and month, in previous years.
List<T> onThisDay<T>(
  Iterable<T> all,
  DateTime Function(T) date,
  DateTime now,
) => all.where((i) {
  final d = date(i);
  return d.day == now.day && d.month == now.month && d.year < now.year;
}).toList();

List<T> recent<T>(
  Iterable<T> all,
  DateTime Function(T) date,
  DateTime now, {
  int days = 30,
}) {
  final limit = now.subtract(Duration(days: days));
  return all.where((i) => date(i).isAfter(limit)).toList();
}

/// Streak of consecutive sorting days after sorting on [today].
int nextStreak(int streak, DateTime? last, DateTime today) {
  if (last == null) return 1;
  final gap = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(last.year, last.month, last.day)).inDays;
  if (gap == 0) return streak;
  return gap == 1 ? streak + 1 : 1;
}

/// Date (in seconds) used to file a photo. Without a capture date Android only
/// knows when the file was added to the phone, which is wrong after moving to
/// a new one: an older modification date is closer to the truth.
int mediaDateSeconds(int takenMillis, int addedSeconds, int modifiedSeconds) {
  final created = takenMillis > 0 ? takenMillis ~/ 1000 : addedSeconds;
  return modifiedSeconds > 0 && modifiedSeconds < created
      ? modifiedSeconds
      : created;
}

String formatBytes(int bytes, {bool french = false}) {
  String f(double v) {
    final s = v.toStringAsFixed(v < 10 ? 1 : 0);
    return french ? s.replaceAll('.', ',') : s;
  }

  if (bytes >= 1 << 30) {
    return '${f(bytes / (1 << 30))} ${french ? 'Go' : 'GB'}';
  }
  if (bytes >= 1 << 20) {
    return '${f(bytes / (1 << 20))} ${french ? 'Mo' : 'MB'}';
  }
  return '${(bytes / 1024).ceil()} ${french ? 'Ko' : 'KB'}';
}
