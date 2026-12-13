part of 'my_day.dart';

/// No paid UI appears in the child flow. Expired plans remain readable and
/// reusable as the everyday routine, including custom photos.
class _Planner extends StatefulWidget {
  const _Planner({
    required this.store,
    required this.access,
    required this.language,
  });
  final DayStore store;
  final FamilyAccess access;
  final String language;
  @override
  State<_Planner> createState() => _PlannerState();
}

class _PlannerState extends State<_Planner> {
  bool _busy = false;
  DayPlan get plan => widget.store.plan;

  Future<void> _edit(int day) async {
    final subscribed = widget.access.subscribed;
    final existing = plan.schedule[day];
    if (!subscribed && existing == null) return;
    final copy = t.planner;
    final result = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
        builder: (_) => Theme(
          data: Theme.of(context),
          child: _DayEditor(
            store: widget.store,
            language: widget.language,
            initial: existing ?? plan.usual,
            weekday: day,
            readOnly: !subscribed,
          ),
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (subscribed && !widget.access.subscribed) {
      _error(context);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.store.refresh(DateTime.now());
      if (!mounted) return;
      final newPlan = subscribed
          ? plan.scheduleDays([day], result).selectDay(true)
          : plan.plan(result);
      await widget.store.save(newPlan);
      if (mounted && !subscribed) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(copy.reused)));
      }
    } catch (_) {
      if (mounted) _error(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.access,
    builder: (context, _) {
      final subscribed = widget.access.subscribed;
      final copy = t.planner;
      final tasks = _steps(widget.store);
      return Scaffold(
        appBar: AppBar(title: Text(copy.title)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    subscribed ? copy.hint : copy.manual,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 14),
                  for (final day in [1, 2, 3, 4, 5, 6, 7])
                    if (subscribed || plan.schedule.containsKey(day))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OutlinedButton(
                          onPressed: _busy ? null : () => _edit(day),
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.all(14),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surface,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      copy.days[day - 1],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    if (!plan.schedule.containsKey(day))
                                      Text(copy.defaultPlan),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        for (final id
                                            in plan.schedule[day] ?? plan.usual)
                                          if (tasks[id] case final step?)
                                            Semantics(
                                              label: step.label,
                                              child: step.draw(44),
                                            ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
