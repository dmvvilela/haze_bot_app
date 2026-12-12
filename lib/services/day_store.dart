import 'dart:convert';
import 'dart:io';

import '../models/day_plan.dart';
import 'board_card_store.dart';

/// The routine uses references to the board's cards. Editing a picture updates
/// both views, and removing it leaves no second copy in the routine.
class DayStore {
  DayStore._(this._file, this.cards);
  final File _file;
  final BoardCardStore cards;
  late DayPlan _plan;
  DayPlan get plan => _plan;

  static Future<DayStore> open({Directory? directory, DateTime? now}) async {
    final root = directory ?? await BoardCardStore.privateDirectory();
    final file = File('${root.path}/day.json');
    final store = DayStore._(file, await BoardCardStore.open(directory: root));
    final today = now ?? DateTime.now();
    store._plan = await file.exists()
        ? DayPlan.fromJson(jsonDecode(await file.readAsString()))
        : DayPlan.initial(today);
    await store.refresh(today);
    return store;
  }

  Future<void> refresh(DateTime now) async {
    final valid = {
      for (final task in DayTask.values) task.name,
      for (final card in cards.cards) card.id,
    };
    var updated = plan.forDay(now);
    if (!updated.steps.every(valid.contains)) {
      updated = updated.plan(updated.steps.where(valid.contains));
    }
    if (updated != plan) await save(updated);
  }

  Future<void> save(DayPlan updated) async {
    final pending = File('${_file.path}.tmp');
    try {
      await pending.writeAsString(jsonEncode(updated.toJson()), flush: true);
      await pending.rename(_file.path);
      _plan = updated;
    } finally {
      if (await pending.exists()) await pending.delete();
    }
  }
}
