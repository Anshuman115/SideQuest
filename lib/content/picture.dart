/// What a drawing says about one of its parts. Always shown with words too.
enum Tone { plain, bad, good }

/// A drawing of one possible run of events. It is plain data, so it can be
/// drawn, listed for large text and read aloud from the same source.
sealed class Picture {
  const Picture(this.caption);

  /// Says which run is shown, such as "If both taps arrive together".
  final String caption;

  /// The whole drawing in words, in reading order.
  List<PictureLine> get lines;
}

class PictureLine {
  const PictureLine(this.text, [this.tone = Tone.plain]);
  final String text;
  final Tone tone;
}

/// Who sent what to whom, from top to bottom.
class Messages extends Picture {
  const Messages(super.caption, {required this.actors, required this.signals});

  /// Two to four, from left to right.
  final List<String> actors;
  final List<Signal> signals;

  @override
  List<PictureLine> get lines => [
    for (final signal in signals)
      PictureLine(
        signal.isNote
            ? '${actors[signal.from]}: ${signal.text}'
            : '${actors[signal.from]} to ${actors[signal.to]}: ${signal.text}'
                  '${signal.lost ? ' (lost)' : ''}',
        signal.tone,
      ),
  ];
}

class Signal {
  const Signal(this.from, this.to, this.text, {this.tone = Tone.plain})
    : lost = false;

  /// Sent, but never arrives.
  const Signal.lost(this.from, this.to, this.text)
    : lost = true,
      tone = Tone.bad;

  /// Something one actor does or knows, without sending anything.
  const Signal.note(int actor, this.text, {this.tone = Tone.plain})
    : from = actor,
      to = actor,
      lost = false;

  /// Positions in [Messages.actors].
  final int from;
  final int to;
  final String text;
  final bool lost;
  final Tone tone;

  bool get isNote => from == to;
}

/// A limited number of places, how many are taken and who is waiting.
class Slots extends Picture {
  const Slots(super.caption, this.rows);
  final List<SlotRow> rows;

  @override
  List<PictureLine> get lines => [
    for (final row in rows) PictureLine('${row.label}: ${row.count}', row.tone),
  ];
}

class SlotRow {
  const SlotRow(
    this.label, {
    required this.used,
    required this.of,
    this.waiting = 0,
    this.note,
    this.tone = Tone.plain,
  });

  final String label;
  final int used;

  /// At most 24, so every place can be drawn.
  final int of;
  final int waiting;
  final String? note;
  final Tone tone;

  String get count =>
      '$used of $of in use'
      '${waiting > 0 ? ', $waiting waiting' : ''}'
      '${note == null ? '' : '. $note'}';
}

/// Lengths on one scale: spans of time, or amounts next to a limit.
class Bars extends Picture {
  const Bars(
    super.caption, {
    required this.unit,
    required this.bars,
    this.limit,
  });
  final String unit;
  final List<Bar> bars;
  final Limit? limit;

  @override
  List<PictureLine> get lines => [
    for (final bar in bars)
      PictureLine('${bar.label}: ${amount(bar)}', bar.tone),
    if (limit case final limit?)
      PictureLine('${limit.label}: ${withUnit(number(limit.at))}'),
  ];

  String amount(Bar bar) => bar.start == 0
      ? withUnit(number(bar.end))
      : withUnit('${number(bar.start)} to ${number(bar.end)}');

  String withUnit(String value) =>
      unit.startsWith('%') ? '$value$unit' : '$value $unit';

  /// 1200 as "1,200" and 3.60 as "3.6".
  static String number(num value) {
    final [whole, ...rest] = '$value'.split('.');
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );
    return rest.isEmpty || rest.single == '0'
        ? grouped
        : '$grouped.${rest.single}';
  }
}

class Bar {
  const Bar(this.label, this.start, this.end, {this.tone = Tone.plain});

  /// An amount, drawn from zero.
  const Bar.amount(this.label, this.end, {this.tone = Tone.plain}) : start = 0;

  final String label;
  final num start;
  final num end;
  final Tone tone;
}

class Limit {
  const Limit(this.label, this.at);
  final String label;
  final num at;
}

/// What each machine, copy or version holds at one moment.
class Holders extends Picture {
  const Holders(super.caption, this.holders);
  final List<Holder> holders;

  @override
  List<PictureLine> get lines => [
    for (final holder in holders)
      PictureLine('${holder.name}: ${holder.holds.join('. ')}', holder.tone),
  ];
}

class Holder {
  const Holder(this.name, this.holds, {this.tone = Tone.plain});
  final String name;
  final List<String> holds;
  final Tone tone;
}
