const List<String> _shortNames = [
  'Seg',
  'Ter',
  'Qua',
  'Qui',
  'Sex',
  'Sáb',
  'Dom',
];

/// Nome curto do dia, de 1 (segunda) a 7 (domingo).
String weekdayShortName(int weekday) => _shortNames[weekday - 1];

/// "Seg, Qui" ou "Todos os dias".
String formatWeekdays(Set<int> weekdays) {
  if (weekdays.length == 7) return 'Todos os dias';
  final sorted = weekdays.toList()..sort();
  return sorted.map(weekdayShortName).join(', ');
}

/// "08:05".
String formatTime(int hour, int minute) {
  return '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';
}
