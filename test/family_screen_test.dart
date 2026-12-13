import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/services/family_access.dart';
import 'package:haze_bot_app/services/haze_plus_controller.dart';
import 'package:haze_bot_app/widgets/adult.dart';
import 'package:haze_bot_app/widgets/family_screen.dart';
import 'package:haze_bot_app/widgets/report_reply.dart';
import 'adult_helper.dart';
import 'support/fake_plus_store.dart';

class _Shop implements FamilyShop {
  FamilyPeriod? charged;
  @override
  Future<Map<FamilyPeriod, String>> prices() async => {
    FamilyPeriod.annual: '€28.50',
  };
  @override
  Future<FamilyGrant?> buy(FamilyPeriod period) async {
    charged = period;
    return FamilyGrant(period, DateTime.now().add(const Duration(days: 365)));
  }

  @override
  Future<FamilyGrant?> restore() async => null;
}

void main() {
  testWidgets(
    'An incorrect adult answer and dismissal do not authorize access',
    (tester) async {
      LocaleSettings.setLocaleSync(AppLocale.en);
      var granted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  granted = await askAdult(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('adult-answer')), '0');
      await tester.tap(find.text(t.planner.confirm));
      await tester.pumpAndSettle();
      expect(find.text(t.planner.incorrect), findsOneWidget);
      expect(granted, isFalse);
      await tester.tap(find.text(t.cards.cancel));
      await tester.pumpAndSettle();
      expect(granted, isFalse);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await solveGate(tester);
      await tester.tap(find.text(t.planner.confirm));
      await tester.pumpAndSettle();
      expect(granted, isTrue);
    },
  );

  testWidgets(
    'Only a selected category is submitted, failed reports allow retry',
    (tester) async {
      LocaleSettings.setLocaleSync(AppLocale.en);
      final sent = <ReplyConcern>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => reportReply(
                  context,
                  submit: (reason) async {
                    sent.add(reason);
                    return sent.length == 2;
                  },
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text(t.planner.reasons[2]));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.planner.send));
      await tester.pumpAndSettle();
      expect(find.text(t.planner.sendError), findsOneWidget);
      await tester.tap(find.text(t.planner.send));
      await tester.pumpAndSettle();
      expect(sent, [ReplyConcern.unkind, ReplyConcern.unkind]);
      expect(find.text(t.planner.sent), findsOneWidget);
    },
  );

  for (final locale in [AppLocale.en, AppLocale.pt]) {
    testWidgets(
      'Only the available store period is sold at the displayed price in ${locale.name}',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        LocaleSettings.setLocaleSync(locale);
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final shop = _Shop();
        final plus = HazePlusController(
          store: FakePlusStore(),
          family: FamilyAccess(shop: shop)..ready = true,
        );
        addTearDown(plus.dispose);
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.6)),
              child: child!,
            ),
            home: FamilyScreen(plus: plus, hasSavedPlans: false),
          ),
        );
        await tester.pumpAndSettle();
        final button = find.text(
          t.planner.subscribe(price: t.planner.perYear(price: '€28.50')),
        );
        await tester.scrollUntilVisible(button, 140);
        await tester.pumpAndSettle();
        await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
        await tester.pumpAndSettle();
        expect(find.text(t.planner.monthly), findsNothing);
        expect(shop.charged, isNull);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(shop.charged, FamilyPeriod.annual);
        expect(plus.ownsPlus, isFalse);
        await tester.drag(find.byType(ListView), const Offset(0, 2400));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text(t.planner.plan), 120);
        await tester.pumpAndSettle();
        expect(find.text(t.planner.plan), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
