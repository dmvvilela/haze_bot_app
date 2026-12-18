import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/song.dart';
import '../services/song_player.dart';
import '../theme/haze_theme.dart';
import 'communication_board.dart';

const _gold = Color(0xffffdb82);
const _paper = Color(0xfffff7e8);
const _muted = Color(0xffbac8df);

class SingAlong extends StatefulWidget {
  const SingAlong({super.key, required this.song});
  final HazeSong song;

  @override
  State<SingAlong> createState() => _SingAlongState();
}

class _SingAlongState extends State<SingAlong> with WidgetsBindingObserver {
  SongPlayer? _player;
  bool _error = false;
  bool _resumeDrag = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    try {
      final lines = await widget.song.lyrics();
      if (!mounted) return;
      final robot = context.read<RobotFaceCubit>();
      setState(
        () => _player = SongPlayer(widget.song, lines, SongAudio(robot.voice)),
      );
    } catch (e) {
      debugPrint('Song cues unavailable: $e');
      if (mounted) setState(() => _error = true);
    }
  }

  void _pause() {
    _resumeDrag = false;
    _player?.pause();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _player?.dispose();
    super.dispose();
  }

  Widget _controls(SongPlayer player, bool compact) {
    final copy = t.songs;
    final song = widget.song;
    final at = player.index;
    final lines = player.lines;
    final playLabel = player.playing
        ? copy.pause
        : player.failed
        ? copy.retry
        : player.finished
        ? copy.replay
        : copy.play;
    final size = compact ? 54.0 : 76.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (player.failed) Text(copy.unavailable, textAlign: TextAlign.center),
        Row(
          children: [
            Text(
              player.finished ? song.durationLabel : songTime(player.position),
              style: _timeStyle,
            ),
            Expanded(
              child: Slider(
                activeColor: _gold,
                inactiveColor: const Color(0xff42516e),
                value: player.position.toDouble(),
                max: song.lengthMs.toDouble(),
                semanticFormatterCallback: (ms) =>
                    '${copy.position} ${songTime(ms.round())}',
                onChangeStart: (_) {
                  _resumeDrag = player.playing;
                  player.pause();
                },
                onChanged: (ms) => player.seek(ms.round()),
                onChangeEnd: (_) {
                  if (_resumeDrag && !player.finished) unawaited(player.play());
                  _resumeDrag = false;
                },
              ),
            ),
            Text(song.durationLabel, style: _timeStyle),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: compact ? 10 : 20,
          children: [
            IconButton(
              tooltip: copy.previous,
              iconSize: 34,
              enableFeedback: false,
              onPressed: player.position == 0
                  ? null
                  : () => player.seek(at == 0 ? 0 : lines[at - 1].start),
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            IconButton.filled(
              tooltip: playLabel,
              style: IconButton.styleFrom(
                fixedSize: Size.square(size),
                enableFeedback: false,
                backgroundColor: _gold,
                foregroundColor: const Color(0xff172443),
              ),
              iconSize: size * .62,
              onPressed: player.playing ? _pause : () => player.play(),
              icon: Icon(
                player.playing
                    ? Icons.pause_rounded
                    : player.finished
                    ? Icons.replay_rounded
                    : Icons.play_arrow_rounded,
              ),
            ),
            IconButton(
              tooltip: copy.next,
              iconSize: 34,
              enableFeedback: false,
              onPressed: at + 1 >= lines.length
                  ? null
                  : () => player.seek(lines[at + 1].start),
              icon: const Icon(Icons.skip_next_rounded),
            ),
          ],
        ),
        if (!compact) const SizedBox(height: 12),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: _gold,
            enableFeedback: false,
            minimumSize: const Size(48, 48),
          ),
          onPressed: at == lines.length
              ? null
              : () => player.play(lineOnly: true),
          icon: const Icon(Icons.replay_rounded),
          label: Text(copy.line, textAlign: TextAlign.center),
        ),
      ],
    );
  }

  static const _timeStyle = TextStyle(
    color: _muted,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  Widget _stage(SongPlayer player, bool still) {
    return LayoutBuilder(
      builder: (context, size) {
        final wide =
            size.maxWidth > 600 && size.maxWidth > size.maxHeight * 1.23;
        final short = size.maxHeight < 500;
        final gap = short ? 8.0 : 18.0;
        final artWidth = wide
            ? size.maxWidth * .53
            : math.min(size.maxWidth, size.maxHeight * .78);
        final art = SizedBox(
          width: artWidth,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(short ? 16 : 26),
              child: AnimatedSwitcher(
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 350),
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, ?current],
                ),
                child: Image.asset(
                  widget.song.picture(player.index),
                  key: ValueKey(player.index),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        );
        final words = _Lyrics(player: player, compact: short);
        final controls = _controls(player, short);
        // Keep the transport reachable even when the system font is enlarged.
        final large = MediaQuery.textScalerOf(context).scale(16) > 22;
        final scroll = large || size.maxHeight < (wide ? 325 : 530);
        final panel = Column(
          mainAxisSize: scroll ? MainAxisSize.min : MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!wide) art,
            if (scroll)
              Padding(
                padding: EdgeInsets.symmetric(vertical: gap),
                child: words,
              )
            else
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    key: ValueKey(player.index),
                    padding: EdgeInsets.symmetric(vertical: gap),
                    child: words,
                  ),
                ),
              ),
            controls,
          ],
        );
        final content = scroll ? SingleChildScrollView(child: panel) : panel;
        if (!wide) return Center(child: content);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(flex: 53, child: art),
            SizedBox(width: gap * 1.5),
            Expanded(flex: 47, child: content),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final still =
        context.select((RobotFaceCubit c) => c.state.config.gentleMotion) ||
        MediaQuery.disableAnimationsOf(context);
    final player = _player;
    return PopScope<void>(
      onPopInvokedWithResult: (popped, _) {
        if (popped) _pause();
      },
      child: Theme(
        data: HazeTheme.of(true),
        child: Scaffold(
          backgroundColor: const Color(0xff111b34),
          appBar: AppBar(
            backgroundColor: const Color(0xff111b34),
            title: Text(
              widget.song.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, height: 1.1),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: t.board.open,
                icon: const Icon(Icons.grid_view_rounded),
                onPressed: () {
                  _pause();
                  openCommunicationBoard(context);
                },
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1320,
                  maxHeight: 1050,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: player != null
                      ? ListenableBuilder(
                          listenable: player,
                          builder: (context, _) => _stage(player, still),
                        )
                      : _error
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(t.songs.unavailable),
                            TextButton(
                              onPressed: () {
                                setState(() => _error = false);
                                _load();
                              },
                              child: Text(t.songs.retry),
                            ),
                          ],
                        )
                      : const CircularProgressIndicator(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Lyrics extends StatelessWidget {
  const _Lyrics({required this.player, required this.compact});
  final SongPlayer player;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final at = player.index;
    final lines = player.lines;
    if (at == lines.length) {
      return const Icon(Icons.favorite_rounded, color: _gold, size: 42);
    }
    final line = lines[at];
    final active = line.wordAt(player.position);
    final scale = MediaQuery.sizeOf(context).shortestSide >= 600 ? 1.25 : 1.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: line.words.join(' '),
          excludeSemantics: true,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 3,
            runSpacing: 4,
            children: [
              for (final (i, word) in line.words.indexed)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    color: active == i ? _gold : Colors.transparent,
                  ),
                  child: Text(
                    word,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: (compact ? 22 : 29) * scale,
                      height: 1.22,
                      color: active == i ? const Color(0xff182342) : _paper,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (at + 1 < lines.length) ...[
          SizedBox(height: compact ? 8 : 18),
          Text(
            lines[at + 1].words.join(' '),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: (compact ? 16 : 19) * scale,
              color: _muted,
            ),
          ),
        ],
      ],
    );
  }
}
