import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/models/song.dart';
import 'package:haze_bot_app/widgets/play_screen.dart';
import 'package:haze_bot_app/widgets/sing_along.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (size, scale, language) in [
    (const Size(320, 568), 2.0, AppLocale.pt),
    (const Size(390, 844), 1.0, AppLocale.en),
    (const Size(740, 360), 1.4, AppLocale.pt),
    (const Size(1180, 820), 1.0, AppLocale.en),
    (const Size(1024, 1366), 2.0, AppLocale.pt),
  ]) {
    testWidgets('Songbook is silent until requested at $size × $scale', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'),
            (call) async => call.method == 'getVoices' ? [] : 1,
          );
      final robot = RobotFaceCubit();
      addTearDown(robot.close);
      await tester.pump();
      LocaleSettings.setLocaleSync(language);
      robot.updateLanguage(language == AppLocale.pt ? 'pt-BR' : 'en-US');
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: BlocProvider.value(value: robot, child: const PlayScreen()),
          ),
        ),
      );
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      await tap(find.text(t.songs.title));
      final first = language == AppLocale.pt
          ? HazeSong.street
          : HazeSong.silent;
      expect(find.text(first.title).hitTestable(), findsOneWidget);

      expect(find.textContaining(t.songs.portuguese), findsNWidgets(2));
      // Don't reuse a Future tied to a previous widget test's fake clock.
      rootBundle.evict('assets/songs/${first.id}.json');
      await tap(find.text(first.title));
      await tester.pump();
      expect(find.byType(SingAlong), findsOneWidget);
      expect(find.byTooltip(t.songs.play), findsOneWidget);
      await tap(find.byTooltip(t.songs.next));
      expect(
        tester.widget<Slider>(find.byType(Slider)).value,
        greaterThan(10000),
      );
      await tap(find.byTooltip(t.songs.previous));
      expect(tester.widget<Slider>(find.byType(Slider)).value, lessThan(6000));
      expect(find.byTooltip(t.songs.pause), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      robot.toggleSound();
      await tester.pump();
      await tester.pump();
      expect(find.text(t.family.muted), findsOneWidget);
      await tap(find.text(first.title));
      expect(find.byType(SingAlong), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
