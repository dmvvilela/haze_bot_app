import 'board_word.dart';

enum DayTask { teeth, clothes, breakfast, shoes, bag, tidy }

enum Support { together, time, quiet }

/// Only a deliberate share creates an entry. One entry per local calendar
/// day, with no task log, chat text, photo or board usage attached.
class DayNote {
  DayNote({this.feeling, this.helped}) {
    if (feeling == null && helped == null ||
        feeling != null && feeling!.group != BoardGroup.feelings) {
      throw const FormatException('Invalid daily note');
    }
  }

  final BoardWord? feeling;
  final Support? helped;

  Map<String, String> toJson() => {
    if (feeling != null) 'feeling': feeling!.name,
    if (helped != null) 'helped': helped!.name,
  };

  factory DayNote.fromJson(Map<String, dynamic> data) => DayNote(
    feeling: data['feeling'] == null
        ? null
        : BoardWord.values.byName(data['feeling']),
    helped: data['helped'] == null
        ? null
        : Support.values.byName(data['helped']),
  );
}

enum DayStage { checkIn, choose, doing, resting, finished }

/// Calendar dates are represented as UTC midnights using local components.
/// This keeps "seven days" independent of daylight saving changes.
DateTime dayKey(DateTime now) => DateTime.utc(now.year, now.month, now.day);

class DayPlan {
  DayPlan._({
    required this.date,
    required this.steps,
    List<String>? usual,
    this.schedule = const {},
    this.done = const [],
    this.current,
    this.started = false,
    this.paused = false,
    this.notes = const {},
  }) : usual = usual ?? steps;

  factory DayPlan.initial(DateTime now) =>
      DayPlan._(date: dayKey(now), steps: const ['shoes', 'bag']);

  final DateTime date;
  final List<String> steps;

  /// The free everyday plan is separate from today's selection.
  final List<String> usual;
  final Map<int, List<String>> schedule;
  final List<String> done;
  final String? current;
  final bool started;
  final bool paused;
  final Map<DateTime, DayNote> notes;

  Iterable<String> get pending => steps.where((id) => !done.contains(id));
  String? get next => pending.where((id) => id != current).firstOrNull;
  DayStage get stage {
    if (paused) return DayStage.resting;
    if (!started) return DayStage.checkIn;
    if (current != null) return DayStage.doing;
    if (steps.isNotEmpty && pending.isEmpty) return DayStage.finished;
    return DayStage.choose;
  }

  DayPlan forDay(DateTime now) {
    final today = dayKey(now);
    if (today == date) return this;
    return DayPlan._(
      date: today,
      steps: usual,
      schedule: schedule,
      notes: _week(notes, today),
    );
  }

  static Map<DateTime, DayNote> _week(
    Map<DateTime, DayNote> notes,
    DateTime today,
  ) => Map.unmodifiable(
    Map.fromEntries(
      notes.entries.where(
        (entry) =>
            !entry.key.isAfter(today) && today.difference(entry.key).inDays < 7,
      ),
    ),
  );

  DayPlan plan(Iterable<String> ids) {
    final next = List<String>.unmodifiable(ids.toSet());
    return _withSteps(next, baseline: next);
  }

  /// A renewal, refund or delayed receipt must never reset a child's progress.
  DayPlan selectDay(bool enabled) {
    if (started) return this;
    final selected = enabled ? schedule[date.weekday] ?? usual : usual;
    if (steps.length == selected.length &&
        !steps.asMap().entries.any((e) => e.value != selected[e.key])) {
      return this;
    }
    return _withSteps(selected);
  }

  DayPlan scheduleDays(Iterable<int> weekdays, Iterable<String> ids) {
    final next = Map.of(schedule);
    final order = List<String>.unmodifiable(ids.toSet());
    for (final day in weekdays) {
      if (day < 1 || day > 7) throw const FormatException('Invalid weekday');
      if (order.isEmpty) {
        next.remove(day);
      } else {
        next[day] = order;
      }
    }
    return _withSteps(steps, week: Map.unmodifiable(next));
  }

  DayPlan keepCards(Set<String> valid) {
    if (steps.every(valid.contains) &&
        usual.every(valid.contains) &&
        schedule.values.every((row) => row.every(valid.contains))) {
      return this;
    }
    List<String> clean(List<String> row) =>
        List.unmodifiable(row.where(valid.contains));
    final week = schedule.map((day, row) => MapEntry(day, clean(row)))
      ..removeWhere((_, row) => row.isEmpty);
    return _withSteps(
      clean(steps),
      baseline: clean(usual),
      week: Map.unmodifiable(week),
    );
  }

  DayPlan _withSteps(
    List<String> order, {
    List<String>? baseline,
    Map<int, List<String>>? week,
  }) {
    return DayPlan._(
      date: date,
      steps: order,
      usual: baseline ?? usual,
      schedule: week ?? schedule,
      done: List.unmodifiable(done.where(order.contains)),
      current: order.contains(current) ? current : null,
      started: started,
      paused: paused,
      notes: notes,
    );
  }

  DayPlan _progress({
    String? task,
    List<String>? completed,
    bool rest = false,
  }) => DayPlan._(
    date: date,
    steps: steps,
    usual: usual,
    schedule: schedule,
    done: completed ?? done,
    current: task,
    started: true,
    paused: rest,
    notes: notes,
  );

  DayPlan choose() => _progress();
  DayPlan pause() => _progress(task: current, rest: true);
  DayPlan resume() => _progress(task: current);
  DayPlan start(String id) => pending.contains(id) ? _progress(task: id) : this;

  DayPlan finishStep() {
    if (stage != DayStage.doing) return this;
    return _progress(completed: List.unmodifiable([...done, current!]));
  }

  DayPlan undo() => done.isEmpty
      ? this
      : _progress(
          task: done.last,
          completed: List.unmodifiable(done.take(done.length - 1)),
        );

  DayPlan note(DateTime day, DayNote? value) {
    final entries = {...notes};
    if (value == null) {
      entries.remove(day);
    } else {
      entries[day] = value;
    }
    return DayPlan._(
      date: date,
      steps: steps,
      usual: usual,
      schedule: schedule,
      done: done,
      current: current,
      started: started,
      paused: paused,
      notes: _week(entries, date),
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'steps': steps,
    'usual': usual,
    'schedule': {for (final e in schedule.entries) e.key.toString(): e.value},
    'done': done,
    'current': current,
    'started': started,
    'paused': paused,
    'notes': {
      for (final e in notes.entries) e.key.toIso8601String(): e.value.toJson(),
    },
  };

  factory DayPlan.fromJson(Map<String, dynamic> data) {
    final date = DateTime.parse(data['date']);
    final steps = List<String>.unmodifiable(data['steps']);
    final usual = List<String>.unmodifiable(data['usual'] ?? steps);
    final schedule = <int, List<String>>{};
    for (final e in (data['schedule'] as Map<String, dynamic>? ?? {}).entries) {
      final day = int.parse(e.key);
      final row = List<String>.unmodifiable(e.value);
      if (day < 1 ||
          day > 7 ||
          row.isEmpty ||
          row.toSet().length != row.length) {
        throw const FormatException('Invalid weekly plan');
      }
      schedule[day] = row;
    }
    final done = List<String>.unmodifiable(data['done']);
    final current = data['current'] as String?;
    if (usual.toSet().length != usual.length ||
        steps.toSet().length != steps.length ||
        done.toSet().length != done.length ||
        !done.every(steps.contains) ||
        current != null &&
            (!steps.contains(current) || done.contains(current))) {
      throw const FormatException('Invalid routine');
    }
    return DayPlan._(
      date: date,
      steps: steps,
      done: done,
      current: current,
      usual: usual,
      schedule: Map.unmodifiable(schedule),
      started: data['started'] as bool,
      paused: data['paused'] as bool,
      notes: _week({
        for (final e in (data['notes'] as Map<String, dynamic>).entries)
          DateTime.parse(e.key): DayNote.fromJson(e.value),
      }, date),
    );
  }
}
