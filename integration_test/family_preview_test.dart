import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/services/family_access.dart';
import 'package:haze_bot_app/services/haze_plus_controller.dart';
import 'package:haze_bot_app/theme/haze_theme.dart';
import '../test/adult_helper.dart';

/// Run only on disposable simulators with no personal data. The scenario
/// edits the local Monday routine. Store prices are fixtures and no payment occurs.
class _PreviewShop implements FamilyShop {
  _PreviewShop(this.portuguese);
  final bool portuguese;
  @override
  Future<Map<FamilyPeriod, String>> prices() async => {
    FamilyPeriod.monthly: portuguese ? r'R$ 14,90' : r'$3.99',
    FamilyPeriod.annual: portuguese ? r'R$ 119,90' : r'$29.99',
  };
  @override
  Future<FamilyGrant?> buy(FamilyPeriod period) async =>
      FamilyGrant(period, DateTime.now().add(const Duration(days: 30)));
  @override
  Future<FamilyGrant?> restore() async => null;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const device = String.fromEnvironment(
    'SHOT_DEVICE',
    defaultValue: 'iphone69',
  );
  for (final (locale, lang) in [
    ('en-US', AppLocale.en),
    ('pt-BR', AppLocale.pt),
  ]) {
    testWidgets('Family on $device in $locale', (tester) async {
      LocaleSettings.setLocaleSync(lang);
      SharedPreferences.setMockInitialValues({});
      final family = FamilyAccess(shop: _PreviewShop(lang == AppLocale.pt))
        ..ready = true;
      final robot = RobotFaceCubit(plus: HazePlusController(family: family));
      robot.updateLanguage(locale);
      addTearDown(robot.close);
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            theme: HazeTheme.of(false),
            debugShowCheckedModeBanner: false,
            home: BlocProvider.value(
              value: robot,
              child: const RobotFaceScreen(),
            ),
          ),
        ),
      );
      Future<void> settle([int frames = 12]) async {
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 80));
        }
      }

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await settle();
      }

      Future<void> shot(String name) async {
        await binding.takeScreenshot(
          'build/family-preview/$locale/$device/$name',
        );
      }

      await settle(18);
      await shot('01_home');
      await tap(find.byTooltip(t.home.more));
      await tap(find.text(t.planner.name));
      await solveGate(tester);
      await tap(find.text(t.planner.confirm));
      await settle();
      expect(find.text(t.planner.monthly), findsOneWidget);
      await shot('review_monthly');
      await tap(find.text(t.planner.annual));
      await shot('review_annual');
      await tap(find.textContaining(t.planner.subscribe(price: '').trim()));
      expect(family.active, FamilyPeriod.annual);
      await tap(find.text(t.planner.plan));
      await tap(find.text(t.planner.days.first));
      await tap(find.text(t.planner.useDefault));
      await settle();
      await tap(find.text(t.planner.days.first));
      await tap(find.text(t.day.shoes));
      await tap(find.text(t.day.bag));
      await tap(find.text(t.day.teeth));
      await tap(find.text(t.day.clothes));
      await tap(find.text(t.day.breakfast));
      await shot('05_edit');
      await tap(find.text(t.day.savePlan));
      await settle();
      expect(find.text(t.planner.title), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, 450));
      await settle();
      expect(find.text(t.planner.hint), findsOneWidget);
      await shot('06_week');
      await tester.pageBack();
      await settle();
      final kids = find.text(t.family.kids);
      await tap(kids.evaluate().isEmpty ? find.byTooltip(t.family.kids) : kids);
      await tap(find.text(t.family.start));
      await shot('02_kids');
      await tap(find.text(t.family.teddy));
      await tap(find.text(t.family.hug));
      await shot('03_teddy');
      await tester.pageBack();
      await settle();
      await tap(find.text(t.board.open));
      await shot('04_board');
      await tester.pageBack();
      await settle();
      await tap(find.text(t.day.title));
      expect(find.byTooltip(t.day.family), findsNothing);
      await shot('07_day');
      await tester.pageBack();
      await settle();
      await tap(find.text(t.stories.title));
      await shot('08_stories');
    });
  }
}
