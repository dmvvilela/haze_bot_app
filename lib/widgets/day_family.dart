part of 'my_day.dart';

enum _FamilyAction { plan, week, family }

class _DayEditor extends StatefulWidget {
  const _DayEditor({
    required this.store,
    required this.language,
    this.initial,
    this.weekday,
    this.readOnly = false,
  });
  final List<String>? initial;
  final int? weekday;
  final bool readOnly;
  final DayStore store;
  final String language;

  @override
  State<_DayEditor> createState() => _DayEditorState();
}

class _DayEditorState extends State<_DayEditor> {
  late final _order = [...widget.initial ?? widget.store.plan.usual];

  Future<void> _newCard() async {
    final card = await Navigator.push<BoardCard>(
      context,
      MaterialPageRoute(
        builder: (_) => Theme(
          data: Theme.of(context),
          child: BoardCardEditor(
            store: widget.store.cards,
            language: widget.language,
          ),
        ),
      ),
    );
    if (card != null && mounted) setState(() => _order.add(card.id));
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.day;
    final theme = Theme.of(context);
    final tasks = _steps(widget.store);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.weekday == null
              ? copy.edit
              : t.planner.days[widget.weekday! - 1],
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    children: [
                      if (!widget.readOnly)
                        Text(
                          copy.instructions,
                          style: theme.textTheme.bodyLarge,
                        ),
                      if (widget.weekday != null && !widget.readOnly)
                        TextButton(
                          onPressed: () => Navigator.pop(context, <String>[]),
                          child: Text(t.planner.useDefault),
                        ),
                      const SizedBox(height: 16),
                      if (widget.readOnly)
                        for (final id in _order)
                          if (tasks[id] case final task?)
                            ListTile(
                              leading: task.draw(48),
                              title: Text(task.label),
                            ),
                      if (!widget.readOnly)
                        for (final item in tasks.values) ...[
                          _PlanRow(
                            step: item,
                            position: _order.indexOf(item.id),
                            toggle: () => setState(() {
                              if (!_order.remove(item.id)) _order.add(item.id);
                            }),
                          ),
                          const SizedBox(height: 8),
                        ],
                      if (!widget.readOnly)
                        OutlinedButton.icon(
                          onPressed: _newCard,
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(copy.photo),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.check_rounded),
                      label: Text(
                        widget.readOnly ? t.planner.use : copy.savePlan,
                      ),
                      onPressed: _order.isEmpty
                          ? null
                          : () => Navigator.pop(context, _order),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({
    required this.step,
    required this.position,
    required this.toggle,
  });
  final _Step step;
  final int position;
  final VoidCallback toggle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = position >= 0;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: selected ? BorderSide(color: colors.primary, width: 2) : null,
          foregroundColor: colors.onSurface,
          backgroundColor: colors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        ),
        onPressed: toggle,
        child: Row(
          children: [
            step.draw(48),
            const SizedBox(width: 14),
            Expanded(child: Text(step.label)),
            const SizedBox(width: 8),
            if (selected)
              CircleAvatar(
                radius: 18,
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                child: FittedBox(child: Text('${position + 1}')),
              )
            else
              const Icon(Icons.add_circle_outline_rounded),
          ],
        ),
      ),
    );
  }
}

class _Week extends StatefulWidget {
  const _Week({required this.store, required this.language});
  final DayStore store;
  final String language;

  @override
  State<_Week> createState() => _WeekState();
}

class _WeekState extends State<_Week> {
  bool _busy = false;

  Future<void> _delete(DateTime date) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(t.day.forget),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cards.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.day.remove),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    setState(() => _busy = true);
    try {
      final store = widget.store;
      await store.save(store.plan.forDay(DateTime.now()).note(date, null));
    } catch (_) {
      if (mounted) _error(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.day;
    final theme = Theme.of(context);
    final notes = widget.store.plan.notes;
    final days = notes.keys.toList()..sort((a, b) => b.compareTo(a));
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(copy.week)),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(copy.weekHint, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 20),
                  if (notes.isEmpty)
                    HazePanel(
                      child: Text(copy.noNotes, textAlign: TextAlign.center),
                    ),
                  for (final date in days) ...[
                    HazePanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  MaterialLocalizations.of(
                                    context,
                                  ).formatMediumDate(date),
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              IconButton(
                                tooltip: copy.remove,
                                onPressed: _busy ? null : () => _delete(date),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                          _NoteContents(notes[date]!, widget.language),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    copy.question,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteContents extends StatelessWidget {
  const _NoteContents(this.note, this.language);
  final DayNote note;
  final String language;

  @override
  Widget build(BuildContext context) {
    Widget line(Widget picture, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(width: 46, child: picture),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (note.feeling case final feeling?)
          line(
            CardArt(picture: feeling, size: 46),
            feeling.text(language).phrase,
          ),
        if (note.helped case final support?)
          line(Icon(support.icon), support.title),
      ],
    );
  }
}
