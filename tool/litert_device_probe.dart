// Run this entry point on a phone with the two model files and spoken WAVs
// staged as described in LOCAL_MODEL_SETUP.md. The regular app never runs it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:haze_bot_app/aurea/aurea_companion.dart';
import 'package:haze_bot_app/aurea/aurea_model.dart';
import 'package:haze_bot_app/services/haze_brain.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final display = ValueNotifier<String>('Preparing device test…');
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: ValueListenableBuilder<String>(
          valueListenable: display,
          builder: (_, text, _) => Text(
            text,
            style: const TextStyle(fontSize: 17, color: Color(0xffffffff)),
          ),
        ),
      ),
    ),
  );
  final directory = await getApplicationDocumentsDirectory();
  final log = File('${directory.path}/haze-probe.jsonl');
  void report(Map<String, Object?> event) {
    final line = jsonEncode(event);
    log.writeAsStringSync('$line\n', mode: FileMode.append, flush: true);
    debugPrint('HAZE_PROBE $line');
    display.value = line;
  }

  try {
    await WakelockPlus.enable();
    await HazeBrain.initialize();
    final catalog = AureaCatalog.decode(
      await rootBundle.loadString('assets/aurea/prototype.json'),
    );
    final tts = FlutterTts();
    await tts.awaitSpeakCompletion(true);
    final networkTrial = File('${directory.path}/model-url.txt');
    var completed = 0;
    for (final voice in [false, true]) {
      final name = voice
          ? 'gemma-4-E2B-it.litertlm'
          : 'gemma3-1b-it-int4.litertlm';
      final file = File('${directory.path}/$name');
      final onlineInstall = !voice && await networkTrial.exists();
      if (!onlineInstall && !await file.exists()) {
        report({'model': name, 'skipped': 'no staged file'});
        continue;
      }
      final brain = onlineInstall
          ? HazeBrain(modelUrl: (await networkTrial.readAsString()).trim())
          : HazeBrain.fromLocalFile(file.path, voicePreview: voice);
      final load = Stopwatch()..start();
      report({'model': name, 'phase': 'loading'});
      await brain.ensureReady();
      if (!brain.isReady) throw StateError('$name failed to load');
      report({'model': name, 'loadMs': load.elapsedMilliseconds});
      try {
        for (final (locale, language, text, audio, expected) in [
          (
            'en-US',
            'English',
            'I am tired. Can you stay with me for a bit?',
            'en.wav',
            RegExp(r'tired|stay with me', caseSensitive: false),
          ),
          (
            'pt-BR',
            'Brazilian Portuguese',
            'Tô cansado. Fica comigo um pouco?',
            'pt.wav',
            RegExp(r'cansad|comigo', caseSensitive: false),
          ),
        ]) {
          await brain.resetConversation();
          final companion = AureaCompanion(catalog);
          final wav = voice
              ? await File('${directory.path}/$audio').readAsBytes()
              : null;
          final elapsed = Stopwatch()..start();
          final message = wav == null
              ? text
              : await brain.transcribe(wav, language: language);
          final transcriptMs = elapsed.elapsedMilliseconds;
          report({
            'model': name,
            'locale': locale,
            'input': message,
            'transcriptMs': transcriptMs,
          });
          if (wav != null && !expected.hasMatch(message)) {
            throw StateError('Transcript missed the spoken request ($locale)');
          }
          final appraisal = await brain.appraise(message);
          companion.observe(appraisal);
          final reply = await brain.respond(
            userText: message,
            companion: companion,
            languageCode: locale,
            builtInReply: '__FALLBACK__',
          );
          if (reply.isEmpty || reply == '__FALLBACK__') {
            throw StateError('No generated reply ($locale)');
          }
          final generatedMs = elapsed.elapsedMilliseconds;
          report({
            'model': name,
            'locale': locale,
            'reply': reply,
            'appraisal': appraisal.values,
            'expression': {
              'warmth': companion.expression.warmth,
              'sorrow': companion.expression.sorrow,
              'tension': companion.expression.tension,
              'openness': companion.expression.openness,
            },
            'generatedMs': generatedMs,
          });
          await tts.setLanguage(locale);
          final voiceInfo = await tts.getVoices;
          if (voiceInfo is List) {
            final local = voiceInfo.whereType<Map>().where(
              (v) =>
                  v['locale'].toString().replaceAll('_', '-') == locale &&
                  v['network_required'].toString() != '1' &&
                  v['network_required'] != true,
            );
            if (local.isNotEmpty) {
              final v = local.first;
              await tts.setVoice({
                'name': v['name'].toString(),
                'locale': v['locale'].toString(),
              });
            }
          }
          // Exercise the same synthesized-file / robot filter path Haze uses.
          await tts.awaitSynthCompletion(true);
          final rendered = File(
            '${Directory.systemTemp.path}/haze-probe-${DateTime.now().microsecondsSinceEpoch}.${Platform.isIOS ? 'caf' : 'wav'}',
          );
          final player = RobotVoiceService();
          int? firstAudioMs;
          player.level.addListener(() {
            if (player.level.value > 0.01) {
              firstAudioMs ??= elapsed.elapsedMilliseconds;
            }
          });
          try {
            final ok = await tts
                .synthesizeToFile(reply, rendered.path, true)
                .timeout(const Duration(seconds: 30));
            final speakReadyMs = elapsed.elapsedMilliseconds;
            if (ok != 1 || !await rendered.exists()) {
              throw StateError('No synthesized voice for $locale');
            }
            final played = await player
                .playWavFile(rendered.path, preset: VoicePreset.robot)
                .timeout(const Duration(seconds: 30));
            if (!played) throw StateError('No playback for $locale');
            report({
              'model': name,
              'locale': locale,
              'speechFileReadyMs': speakReadyMs,
              'firstPlaybackLevelMs': firstAudioMs,
              'played': played,
              'completedMs': elapsed.elapsedMilliseconds,
            });
          } finally {
            await player.dispose();
            if (await rendered.exists()) await rendered.delete();
          }
        }
        completed++;
      } finally {
        await brain.dispose();
      }
    }
    await tts.stop();
    report({'completedModels': completed, 'finished': completed == 2});
  } catch (error, stack) {
    report({
      'failed': error.toString(),
      'trace': stack.toString().split('\n').take(4).join('\n'),
    });
  } finally {
    await WakelockPlus.disable();
  }
}
