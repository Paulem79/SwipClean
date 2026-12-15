import 'package:flutter_test/flutter_test.dart';
import 'package:swipclean/logic.dart';

void main() {
  DateTime id(DateTime d) => d;
  final dates = [
    DateTime(2026, 12, 15, 9),
    DateTime(2026, 12, 1),
    DateTime(2025, 12, 15, 23),
    DateTime(2024, 1, 3),
  ];
  final now = DateTime(2026, 12, 15, 12);

  test('months newest first, chronological inside', () {
    final months = groupByMonth(dates, id);
    expect(months.map((m) => (m.year, m.month)), [
      (2026, 12),
      (2025, 12),
      (2024, 1),
    ]);
    expect(months.first.items, [dates[1], dates[0]]);
  });

  test('on this day: previous years only', () {
    expect(onThisDay(dates, id, now), [dates[2]]);
  });

  test('recents: last 30 days', () {
    expect(recent(dates, id, now), [dates[0], dates[1]]);
  });

  test('daily streak', () {
    expect(nextStreak(0, null, now), 1);
    expect(nextStreak(3, DateTime(2026, 12, 15, 0, 1), now), 3);
    expect(nextStreak(3, DateTime(2026, 12, 14, 23), now), 4);
    expect(nextStreak(3, DateTime(2026, 12, 12), now), 1);
  });

  test('media date: capture date, unless the file is older', () {
    expect(mediaDateSeconds(5000000, 9000, 0), 5000);
    expect(mediaDateSeconds(0, 9000, 0), 9000);
    expect(mediaDateSeconds(0, 9000, 4000), 4000);
    expect(mediaDateSeconds(5000000, 9000, 8000), 5000);
  });

  test('readable sizes in both languages', () {
    expect(formatBytes(4718592), '4.5 MB');
    expect(formatBytes(4718592, french: true), '4,5 Mo');
    expect(formatBytes(2 * (1 << 30)), '2.0 GB');
    expect(formatBytes(500), '1 KB');
  });
}
