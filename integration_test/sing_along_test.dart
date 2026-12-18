import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/models/song.dart';
import 'package:haze_bot_app/theme/haze_theme.dart';
import 'package:haze_bot_app/widgets/play_screen.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Listen, seek, practise and leave all three offline songs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final robot = RobotFaceCubit();
    addTearDown(robot.close);
    await tester.pump();
    robot.updateLanguage('pt-BR');
    LocaleSettings.setLocaleSync(AppLocale.pt);
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: HazeTheme.of(true),
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(value: robot, child: const PlayScreen()),
        ),
      ),
    );
    Future<void> wait([int count = 8]) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await wait();
    }

    Future<void> shot(String name) async {
      if (Platform.isIOS && const bool.fromEnvironment('SONG_PREVIEW')) {
        await binding.takeScreenshot(
          'build/song-preview/${Platform.operatingSystem}/$name',
        );
      }
    }

    await wait();
    await shot('play');
    await tap(find.text(t.songs.title));
    await shot('songs');
    expect(await robot.voice.playbackReady, isTrue);
    final engine = SoLoud.instance;
    List<SoundHandle> active() => engine.activeSounds
        .expand((s) => s.handles)
        .where(engine.getIsValidVoiceHandle)
        .toList();

    for (final song in HazeSong.values) {
      await tap(find.text(song.title));
      expect(active(), isEmpty);
      await tap(find.byTooltip(t.songs.play));
      expect(find.text(t.songs.unavailable), findsNothing);
      final handle = active().single;
      expect(engine.getPosition(handle).inMilliseconds, greaterThan(0));
      expect(
        engine.getLength(engine.activeSounds.single).inMilliseconds,
        closeTo(song.lengthMs, 80),
      );
      await tap(find.byTooltip(t.songs.next));
      final lines = await song.lyrics();
      expect(
        engine.getPosition(handle).inMilliseconds,
        closeTo(lines[1].start + 650, 650),
      );
      await tap(find.byTooltip(t.songs.previous));
      await shot(song.id);
      await tap(find.byTooltip(t.songs.pause));
      expect(engine.getPause(handle), isTrue);
      final at = engine.getPosition(handle);
      await wait(3);
      expect(engine.getPosition(handle), at);
      if (song == HazeSong.street) {
        await tap(find.text(t.songs.line));
        expect(engine.getPause(handle), isFalse);
        await wait(80);
        expect(engine.getPause(handle), isTrue);
        await tap(find.byTooltip(t.songs.play));
        await tap(find.byTooltip(t.board.open));
        expect(engine.getPause(handle), isTrue);
        await tester.pageBack();
        await wait();
        expect(engine.getPause(handle), isTrue);
      }
      await tap(find.byTooltip(t.songs.play));
      if (song == HazeSong.silent) {
        engine.seek(
          handle,
          engine.getLength(engine.activeSounds.single) -
              const Duration(milliseconds: 350),
        );
        await wait(12);
        expect(find.byTooltip(t.songs.replay), findsOneWidget);
        await tap(find.byTooltip(t.songs.replay));
        expect(
          engine.getPosition(active().single).inMilliseconds,
          inInclusiveRange(50, 2000),
        );
      }
      await tester.pageBack();
      await wait();
      expect(active(), isEmpty);
      expect(engine.activeSounds, isEmpty);
    }
    await tester.pageBack();
    await wait();
    expect(find.byType(PlayScreen), findsOneWidget);
  });
}
