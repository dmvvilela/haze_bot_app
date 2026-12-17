// Run from the repository root with dart run tool/render_episode.dart --help.
import 'dart:convert';
import 'dart:io';

typedef Json = Map<String, dynamic>;
const usage = '''
dart run tool/render_episode.dart tool/episodes/episode.json
  --draft             360x640 proof instead of 1080x1920
  --language=en       Render only en or pt-BR (default both)
  --out=directory     Destination (default build/episodes)
  --font=path         A local rounded .ttf with Portuguese accents''';

Future<void> main(List<String> args) async {
  if (args.isEmpty || args.contains('--help')) {
    stdout.writeln(usage);
    return;
  }
  try {
    await render(args);
  } catch (e) {
    stderr.writeln('Episode failed. $e');
    exitCode = 1;
  }
}

Future<void> run(String command, List<String> arguments) async {
  final process = await Process.start(
    command,
    arguments,
    mode: ProcessStartMode.inheritStdio,
  );
  final status = await process.exitCode;
  if (status != 0) {
    throw ProcessException(command, [], 'Exited with code $status', status);
  }
}

Future<void> render(List<String> args) async {
  final script = File(args.first);
  final data = jsonDecode(script.readAsStringSync()) as Json;
  final name = script.uri.pathSegments.last.replaceFirst(
    RegExp(r'\.json$'),
    '',
  );
  var output = Directory('build/episodes');
  var font = File('/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf');
  var languages = ['en', 'pt-BR'];
  var draft = false;
  for (final option in args.skip(1)) {
    switch (option.split('=').first) {
      case '--draft':
        draft = true;
      case '--out':
        output = Directory(option.substring('--out='.length));
      case '--font':
        font = File(option.substring('--font='.length));
      case '--language':
        final locale = option.substring('--language='.length);
        if (!languages.contains(locale)) throw FormatException(usage);
        languages = [locale];
      default:
        throw FormatException(usage);
    }
  }
  if (!font.existsSync()) throw ArgumentError('Supply --font=path/to/font.ttf');
  if (!File('tool/shorts/stage.dart').existsSync()) {
    throw StateError('Run from the Haze app root.');
  }
  for (final cue in data['sounds'] ?? []) {
    soundPath(cue['clip']);
  }
  if ((await Process.run('ffmpeg', ['-version'])).exitCode != 0) {
    throw StateError('FFmpeg is required.');
  }
  output.createSync(recursive: true);
  final work = output.absolute.createTempSync('.stage-');
  final dir = work.path;
  try {
    File('$dir/plan.json').writeAsStringSync(
      jsonEncode({
        'episode': data,
        'languages': languages,
        'font': font.absolute.path,
        'width': draft ? 360 : 1080,
      }),
    );
    await run('flutter', [
      'test',
      '--no-pub',
      '--reporter=expanded',
      '--dart-define=HAZE_STAGE=$dir',
      'tool/shorts/stage.dart',
    ]);
    final track =
        jsonDecode(File('$dir/track.json').readAsStringSync()) as Json;
    await mix(dir, data, track);
    final results = <File, File>{};
    for (final language in languages) {
      final fileName = '$name-$language${draft ? "-draft" : ""}.mp4';
      await encode(dir, language, fileName, data, track, draft);
      results[File('$dir/$fileName')] = File('${output.path}/$fileName');
    }
    for (final result in results.entries) {
      result.key.renameSync(result.value.path);
      stdout.writeln(result.value.absolute.path);
    }
  } finally {
    work.deleteSync(recursive: true);
  }
}

String soundPath(String name) {
  if (RegExp(r'^[a-z0-9_]+$').hasMatch(name)) {
    for (final folder in [
      'assets/sounds/world',
      'assets/voices/chat',
      'tool/shorts/sounds',
    ]) {
      final f = File('$folder/$name.wav');
      if (f.existsSync()) return f.path;
    }
  }
  throw FormatException('Unknown local sound "$name"');
}

const ff = ['-v', 'error', '-nostdin', '-y'];

/// Briefly mute only the song. Keep its playhead moving underneath the
/// action and ramp the edges at sample resolution so the cut doesn't click.
String musicBreaks(Json episode, num duration) {
  final breaks = StringBuffer();
  for (final range in episode['musicBreaks'] ?? []) {
    if (range case [
      num start,
      num end,
    ] when start >= 0 && start < end && end <= duration) {
      breaks.write(
        ",aeval='val(ch)*(clip(($start-t)/0.08,0,1)+clip((t-$end)/0.15,0,1))':c=same",
      );
    } else {
      throw FormatException('Expected [start, end] inside the episode: $range');
    }
  }
  return breaks.toString();
}

/// Mix once. Both cuts share the music, robot hums and frame-locked effects.
Future<void> mix(String dir, Json episode, Json track) async {
  final song = episode['night'] == true ? 'moon' : 'sun';
  final duration = track['frames'] / track['fps'];
  final inputs = ['-stream_loop', '-1', '-i', 'assets/sounds/world/$song.ogg'];
  final music = level(episode['music'] ?? .44);
  final filters = [
    '[0:a]aresample=48000,atrim=duration=$duration,volume=$music${musicBreaks(episode, duration)},'
        'afade=t=in:d=0.08,afade=t=out:st=${duration * .95}:d=${duration * .05}[song]',
  ];
  final stems = StringBuffer('[song]');
  for (final (index, cue) in (track['sounds'] as List).indexed) {
    final id = index + 1;
    final rate = (cue['rate'] as num? ?? 1);
    if (rate < .25 || rate > 4) {
      throw const FormatException('Rate must be between .25 and 4');
    }
    final delay = (cue['at'] * 48000).round();
    inputs.addAll(['-i', soundPath(cue['clip'])]);
    filters.add(
      '[$id:a]aresample=48000,asetrate=${(48000 * rate).round()},'
      'aresample=48000,aformat=channel_layouts=stereo,volume=${level(cue['gain'] ?? .65)},'
      'adelay=${delay}S:all=1[s$id]',
    );
    stems.write('[s$id]');
  }
  filters.add(
    '${stems}amix=inputs=${filters.length}:duration=first:normalize=0,'
    'volume=1.85,alimiter=limit=0.83:level=0:latency=1[mix]',
  );
  await run('ffmpeg', [
    ...ff,
    ...inputs,
    '-filter_complex',
    filters.join(';'),
    '-map',
    '[mix]',
    '-ar',
    '48000',
    '-ac',
    '2',
    '-c:a',
    'aac',
    '-b:a',
    '192k',
    '$dir/audio.m4a',
  ]);
}

num level(num gain) {
  if (gain < 0 || gain > 4) {
    throw const FormatException('Gain must be between 0 and 4');
  }
  return gain;
}

Future<void> encode(
  String dir,
  String language,
  String fileName,
  Json episode,
  Json track,
  bool draft,
) async {
  final fps = track['fps'] as int;
  final inputs = [
    '-framerate',
    '$fps',
    '-i',
    '$dir/%d.png',
    '-i',
    '$dir/audio.m4a',
  ];
  final filters = <String>[];
  var video = '0:v';
  for (final (index, title) in ((episode['titles'] as List?) ?? []).indexed) {
    final first = (title['in'] * fps).round();
    final last = (title['out'] * fps).round() - 1;
    inputs.addAll(['-i', '$dir/$language-$index.png']);
    // A small settle on entry. The layer stays still after five frames.
    final y = title['style'] == 'stamp'
        ? 0
        : "H*.02*pow(max(0,1-(n-$first)/5),2)";
    filters.add(
      "[$video][${index + 2}:v]overlay=y='$y':enable='between(n,$first,$last)'[c$index]",
    );
    video = 'c$index';
  }
  await run('ffmpeg', [
    ...ff,
    ...inputs,
    if (filters.isNotEmpty) ...['-filter_complex', filters.join(';')],
    '-map',
    filters.isEmpty ? video : '[$video]',
    '-map',
    '1:a',
    '-c:v',
    'libx264',
    '-preset',
    draft ? 'veryfast' : 'fast',
    '-threads',
    '5',
    '-crf',
    draft ? '21' : '17',
    '-pix_fmt',
    'yuv420p',
    '-c:a',
    'copy',
    '-movflags',
    '+faststart',
    '$dir/$fileName',
  ]);
}
