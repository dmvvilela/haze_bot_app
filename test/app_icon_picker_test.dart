import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/theme/haze_theme.dart';
import 'package:haze_bot_app/widgets/app_icon_picker.dart';

void main() {
  const channel = MethodChannel('haze/app_icon');
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  setUp(() => LocaleSettings.setLocaleSync(AppLocale.en));
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    LocaleSettings.setLocaleSync(AppLocale.en);
  });

  Future<void> showPicker(WidgetTester tester, {bool dark = false}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HazeTheme.of(dark),
        home: const Scaffold(
          body: AlertDialog(
            content: SizedBox(
              width: 460,
              child: SingleChildScrollView(child: AppIconPicker()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool selected(WidgetTester tester, String label) =>
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, label))
          .onPressed ==
      null;

  testWidgets('reads the launcher on each open and only sends changes', (
    tester,
  ) async {
    String device = 'Mint';
    final changes = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'select') {
        changes.add(call.arguments as String);
        device = call.arguments as String;
      } else {
        expect(call.method, 'current');
      }
      return device;
    });
    await showPicker(tester);
    expect(selected(tester, 'Mint'), isTrue);
    await tester.tap(find.text('Mint'));
    await tester.tap(find.text('Midnight'));
    await tester.pumpAndSettle();
    expect(selected(tester, 'Midnight'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await showPicker(tester);
    expect(selected(tester, 'Midnight'), isTrue);
    await tester.tap(find.text('Mint'));
    await tester.pumpAndSettle();
    expect(selected(tester, 'Mint'), isTrue);
    expect(changes, ['Midnight', 'Mint']);
  });

  testWidgets(
    'checks Android again on return and recovers from a rejected change',
    (tester) async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'current') return 'Mint';
        return call.arguments as String;
      });
      await showPicker(tester);
      expect(find.text(t.ui.appIconAndroidHint), findsOneWidget);
      await tester.tap(find.text('Midnight'));
      await tester.pumpAndSettle();
      expect(selected(tester, 'Midnight'), isTrue);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(selected(tester, 'Mint'), isTrue);
      expect(find.text(t.ui.iconError), findsOneWidget);
    },
  );

  testWidgets('blocks concurrent changes and lets the user retry a failure', (
    tester,
  ) async {
    final reply = Completer<String>();
    var attempts = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'current') return 'Mint';
      attempts++;
      return attempts == 1 ? reply.future : 'Midnight';
    });
    await showPicker(tester);
    await tester.tap(find.text('Midnight'));
    await tester.pump();
    await tester.tap(find.text('Midnight'));
    expect(attempts, 1);
    reply.completeError(PlatformException(code: 'app_icon'));
    await tester.pumpAndSettle();
    expect(selected(tester, 'Mint'), isTrue);
    expect(find.text(t.ui.iconError), findsOneWidget);
    await tester.tap(find.text('Midnight'));
    await tester.pumpAndSettle();
    expect(selected(tester, 'Midnight'), isTrue);
    expect(find.text(t.ui.iconError), findsNothing);
  });

  testWidgets('handles unsupported launchers and closing during an update', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(channel, (call) async => null);
    await showPicker(tester);
    expect(find.text(t.ui.appIcon), findsNothing);
    await tester.pumpWidget(const SizedBox());
    final reply = Completer<String>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'current') return 'Mint';
      return reply.future;
    });
    await showPicker(tester);
    await tester.tap(find.text('Midnight'));
    await tester.pumpWidget(const SizedBox());
    reply.complete('Midnight');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screen Portuguese labels use stable native names', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    LocaleSettings.setLocaleSync(AppLocale.pt);
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'current') return 'Mint';
      expect(call.arguments, 'Midnight');
      return 'Midnight';
    });
    await showPicker(tester, dark: true);
    expect(find.text('Ícone do app'), findsOneWidget);
    await tester.tap(find.text('Meia-noite'));
    await tester.pumpAndSettle();
    expect(selected(tester, 'Meia-noite'), isTrue);
    expect(tester.takeException(), isNull);
  });
}
