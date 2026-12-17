import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/models/haze_world.dart';
import 'package:haze_bot_app/widgets/kids_mode.dart';
import 'package:haze_bot_app/widgets/world_friends.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('carry Teddy and interrupt adventures in Kids mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    LocaleSettings.setLocaleSync(AppLocale.en);
    final robot = RobotFaceCubit();
    addTearDown(robot.close);
    await tester.pump();
    robot.beginKidsMode();
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(value: robot, child: const KidsHome()),
        ),
      ),
    );
    Future<void> waitFor(bool Function() ready) async {
      for (int i = 0; i < 220 && !ready(); i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(ready(), isTrue);
    }

    await tester.tap(find.byIcon(Icons.landscape_rounded));
    await tester.pump();
    await waitFor(() => find.byType(WorldFriends).evaluate().isNotEmpty);
    final life = tester.widget<WorldFriends>(find.byType(WorldFriends)).life;
    final layout = life.layout;
    await waitFor(() => life.time > 1);
    Future<void> carry(Offset to, WorldMoment choice) async {
      final start = tester.getCenter(find.bySemanticsLabel(t.family.hug));
      final gesture = await tester.startGesture(start);
      for (int i = 1; i <= 16; i++) {
        await gesture.moveTo(Offset.lerp(start, to * layout.scale, i / 16)!);
        await tester.pump(const Duration(milliseconds: 32));
      }
      expect(life.carrying, isTrue);
      expect(life.destination, choice);
      await gesture.up();
      await tester.pump();
      expect(life.moment, choice);
    }

    await carry(layout.swing, WorldMoment.ride);
    await waitFor(() => life.ride == 1);
    expect((life.bear - life.seat).distance, closeTo(29, .01));
    await carry(layout.dog - const Offset(0, 32), WorldMoment.chase);
    await waitFor(() => life.hug == 1);
    await carry(layout.face, WorldMoment.hug);
    await waitFor(() => life.hug == 1);

    for (final (label, choice, age) in [
      (t.world.butterfly, WorldMoment.butterfly, 3.9),
      (t.world.blocks, WorldMoment.blocks, 4.8),
      (t.world.fish, WorldMoment.fishing, 6.6),
      (t.world.nap, WorldMoment.nap, 3.0),
    ]) {
      await tester.tap(find.bySemanticsLabel(label));
      await tester.pump();
      expect(life.moment, choice);
      await waitFor(() => life.age >= age);
      expect(life.moment, choice);
    }
    expect(life.asleep, isTrue);
    await tester.tap(find.byTooltip(t.world.kids));
    await tester.pump();
    await waitFor(() => find.byType(WorldFriends).evaluate().isEmpty);
    expect(robot.inKidsMode, isTrue);
    expect(find.byType(KidsHome), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
