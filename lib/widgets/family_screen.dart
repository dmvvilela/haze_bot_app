import 'package:flutter/material.dart';
import '../i18n/strings.g.dart';
import '../models/day_plan.dart';
import '../services/family_access.dart';
import '../services/haze_plus_controller.dart';
import '../theme/haze_theme.dart';
import 'adult.dart';
import 'day_picture.dart';

/// Entered only from the grown-up gate. Prices and coverage come from the
/// platform store, never from a guessed currency or a saved preference.
class FamilyScreen extends StatefulWidget {
  const FamilyScreen({
    super.key,
    required this.plus,
    required this.hasSavedPlans,
  });
  final HazePlusController plus;
  final bool hasSavedPlans;
  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  FamilyAccess get family => widget.plus.family;
  FamilyPeriod _selected = FamilyPeriod.monthly;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_loading) setState(() => _loading = true);
    await widget.plus.initialize();
    if (!family.ready && mounted) await widget.plus.refresh();
    if (mounted) await family.load();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: family,
    builder: (context, _) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      final copy = t.planner;
      final active = family.active;
      final blocked = _loading || family.busy;
      final prices = family.prices;
      final period = prices.containsKey(_selected)
          ? _selected
          : prices.keys.firstOrNull;
      final selectedPrice = prices[period];
      final status = switch (family.status) {
        FamilyStatus.pending => copy.pending,
        FamilyStatus.failed => t.plus.failed,
        FamilyStatus.subscribed => copy.active,
        FamilyStatus.absent => copy.absent,
        FamilyStatus.restored => copy.restored,
        FamilyStatus.unavailable => active == null ? copy.unavailable : null,
        null => null,
      };
      String billed(FamilyPeriod p, String price) => p == FamilyPeriod.annual
          ? copy.perYear(price: price)
          : copy.perMonth(price: price);
      return Scaffold(
        appBar: AppBar(title: Text(copy.name)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
                children: [
                  Text(
                    active == null ? copy.headline : copy.active,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(copy.pitch, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 14),
                  HazePanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        for (final (label, tasks) in [
                          (
                            copy.school,
                            [DayTask.teeth, DayTask.shoes, DayTask.bag],
                          ),
                          (
                            copy.weekend,
                            [DayTask.breakfast, DayTask.clothes, DayTask.tidy],
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    label,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                                Flexible(
                                  child: FittedBox(
                                    child: Row(
                                      children: [
                                        for (final task in tasks)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 8,
                                            ),
                                            child: CustomPaint(
                                              size: const Size.square(42),
                                              painter: DayPicture(task),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (blocked) const LinearProgressIndicator(),
                  if (active == null && !_loading) ...[
                    for (final option in FamilyPeriod.values)
                      if (prices[option] case final price?)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Semantics(
                            selected: period == option,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.all(14),
                                backgroundColor: period == option
                                    ? colors.primary.withValues(alpha: .11)
                                    : colors.surface,
                                side: BorderSide(
                                  color: period == option
                                      ? colors.primary
                                      : colors.outlineVariant,
                                  width: 2,
                                ),
                              ),
                              onPressed: blocked
                                  ? null
                                  : () => setState(() => _selected = option),
                              child: Row(
                                children: [
                                  Icon(
                                    period == option
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      option == FamilyPeriod.annual
                                          ? copy.annual
                                          : copy.monthly,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      billed(option, price),
                                      textAlign: TextAlign.end,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    if (period != null && selectedPrice != null)
                      FilledButton(
                        onPressed:
                            blocked || family.status == FamilyStatus.pending
                            ? null
                            : () => family.purchase(period),
                        child: Text(
                          copy.subscribe(price: billed(period, selectedPrice)),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      TextButton(
                        onPressed: blocked ? null : _load,
                        child: Text(t.plus.retry),
                      ),
                    const SizedBox(height: 8),
                    Text(copy.renewal, style: theme.textTheme.bodyMedium),
                  ],
                  if (status != null && status != copy.active)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Semantics(liveRegion: true, child: Text(status)),
                    ),
                  if (active != null || widget.hasSavedPlans)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: FilledButton.icon(
                        onPressed: blocked
                            ? null
                            : () => Navigator.pop(context, true),
                        icon: const Icon(Icons.calendar_month_rounded),
                        label: Text(active != null ? copy.plan : copy.title),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(copy.saved),
                  const SizedBox(height: 8),
                  Text(copy.normal),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: blocked
                            ? null
                            : () async {
                                if (!family.ready) await _load();
                                if (mounted && family.ready) {
                                  await family.restore();
                                }
                              },
                        child: Text(t.plus.restore),
                      ),
                      TextButton(
                        onPressed: () => openAdultLink(
                          context,
                          theme.platform == TargetPlatform.iOS
                              ? 'https://apps.apple.com/account/subscriptions'
                              : 'https://play.google.com/store/account/subscriptions?package=com.d2vsolutions.haze_bot_app&sku=haze_family',
                          authorized: true,
                        ),
                        child: Text(copy.manage),
                      ),
                      TextButton(
                        onPressed: () =>
                            openAdultLink(context, termsUrl, authorized: true),
                        child: Text(copy.terms),
                      ),
                      TextButton(
                        onPressed: () => openAdultLink(
                          context,
                          privacyUrl,
                          authorized: true,
                        ),
                        child: Text(copy.privacy),
                      ),
                    ],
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
