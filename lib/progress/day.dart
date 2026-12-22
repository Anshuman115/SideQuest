/// A local date without a time, stored as days since 1970.
extension type const Day(int number) {
  Day.of(DateTime time)
    : number =
          DateTime.utc(
            time.year,
            time.month,
            time.day,
          ).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;

  Day operator +(int days) => Day(number + days);
  int operator -(Day other) => number - other.number;
  bool operator <=(Day other) => number <= other.number;
  bool operator <(Day other) => number < other.number;

  DateTime get _date => DateTime.utc(1970, 1, 1 + number);

  /// How a person would say this day on [today]: "tomorrow", "Thursday" or
  /// "14 March".
  String seenFrom(Day today) => switch (this - today) {
    <= 0 => 'today',
    1 => 'tomorrow',
    < 7 => _weekdays[_date.weekday - 1],
    _ => '${_date.day} ${_months[_date.month - 1]}',
  };

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
}
