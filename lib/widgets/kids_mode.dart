import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../aurea/haze_turn.dart';
import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/board_word.dart';
import '../models/day_plan.dart';
import '../models/feeling_story.dart';
import '../models/robot_config.dart';
import '../theme/haze_theme.dart';
import 'board_picture.dart';
import 'adult.dart';
import 'communication_board.dart';
import 'day_scene.dart';
import 'feedback_settings.dart';
import 'haze_face.dart';
import 'haze_world.dart';
import 'my_day.dart';
import 'play_screen.dart';
import 'songbook.dart';
import 'story_scene.dart';
import 'teddy.dart';
import 'teddy_art.dart';

/// A handoff within the app. Device restrictions belong to the OS.
Future<void> openKidsMode(BuildContext context) async {
  FocusScope.of(context).unfocus();
  final robot = context.read<RobotFaceCubit>();
  final copy = t.family;
  var awake = true;
  var songs = false;
  final start = await showDialog<bool>(
    context: context,
    builder: (context) => BlocProvider.value(
      value: robot,
      child: StatefulBuilder(
        builder: (context, update) => AlertDialog(
          scrollable: true,
          title: Text(copy.kids),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(copy.intro),
              if (context.select(
                (RobotFaceCubit c) => c.state.isTimerRunning,
              )) ...[
                const SizedBox(height: 8),
                Text(copy.silentTimer),
              ],
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(copy.awake),
                subtitle: Text(copy.awakeHint),
                value: awake,
                onChanged: (value) => update(() => awake = value),
              ),
              const FeedbackSettings(),
              if (context.select(
                (RobotFaceCubit c) => c.state.config.soundEnabled,
              ))
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.songs.allow),
                  subtitle: Text(t.songs.hint),
                  value: songs,
                  onChanged: (value) => update(() => songs = value),
                ),
              if (Theme.of(context).platform == TargetPlatform.iOS) ...[
                const SizedBox(height: 8),
                Text(
                  copy.guided,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cards.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(copy.start),
            ),
          ],
        ),
      ),
    ),
  );
  if (start != true || !context.mounted) return;

  // One session spans all the child routes. Preserve any existing awake
  // request and serialize platform calls across fast suspend/resume cycles.
  final manageWake = awake && !robot.state.keepScreenAwake;
  var pending = Future<void>.value();
  var requested = false;
  void keepOn(bool value) {
    if (!manageWake || requested == value) return;
    requested = value;
    pending = pending.then((_) async {
      try {
        await WakelockPlus.toggle(enable: value);
      } catch (error) {
        debugPrint('Could not change screen wake setting: $error');
      }
    });
  }

  robot.beginKidsMode(songs: songs && robot.state.config.soundEnabled);
  final lifecycle = AppLifecycleListener(
    onStateChange: (state) {
      final active = state == AppLifecycleState.resumed;
      if (!active) robot.stopBoardSpeech();
      keepOn(active);
    },
  );
  keepOn(WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed);
  try {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            BlocProvider.value(value: robot, child: const KidsHome()),
      ),
    );
  } finally {
    lifecycle.dispose();
    keepOn(false);
    robot.endKidsMode();
    await pending;
  }
}

class KidsHome extends StatelessWidget {
  const KidsHome({super.key});

  Future<void> _leave(BuildContext context) async {
    if (await askAdult(context, leaving: true) && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    final config = robot.state.config;
    final theme = HazeTheme.of(config.isDarkTheme);
    final face = RobotFaceState(
      config: config.copyWith(expression: RobotExpression.happy),
    );
    final small =
        MediaQuery.sizeOf(context).width < 440 ||
        MediaQuery.textScalerOf(context).scale(16) > 24;
    return PopScope<void>(
      canPop: false,
      child: Theme(
        data: theme,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            toolbarHeight: MediaQuery.textScalerOf(context).scale(16) > 24
                ? 100
                : 60,
            title: small ? null : const Text('Haze'),
            actions: [
              Flexible(
                child: Builder(
                  builder: (context) => TextButton.icon(
                    style: TextButton.styleFrom(
                      enableFeedback: false,
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const Icon(Icons.lock_outline_rounded),
                    label: Text(
                      t.family.adults,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(t.family.adults),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                    },
                    onLongPress: () => _leave(context),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, size) {
                final theme = Theme.of(context);
                final wide =
                    size.maxWidth >= 720 && size.maxWidth > size.maxHeight;
                final tablet = size.maxWidth >= 700 && size.maxHeight >= 520;
                final gap = tablet ? 22.0 : 12.0;
                final hello = Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: math.min(
                        size.maxHeight * (wide ? .43 : .23),
                        wide ? 315.0 : 260.0,
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          HazeFace(
                            state: face.copyWith(
                              reaction: HazeReaction.welcome,
                            ),
                            look: robot.plus.look,
                            framed: false,
                          ),
                          const WorldButton(),
                        ],
                      ),
                    ),
                    if (robot.offerSongs) ...[
                      const SongbookButton(),
                      SizedBox(height: gap),
                    ],
                    Text(
                      t.family.invitation,
                      textAlign: TextAlign.center,
                      style:
                          (tablet
                                  ? theme.textTheme.headlineMedium
                                  : theme.textTheme.titleLarge)
                              ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                );
                Widget choice(
                  String label,
                  Widget image,
                  Future<void> Function(BuildContext) show,
                ) {
                  return Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        enableFeedback: false,
                        padding: EdgeInsets.all(tablet ? 14 : 8),
                        backgroundColor: theme.colorScheme.surface,
                        foregroundColor: theme.colorScheme.onSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(tablet ? 30 : 20),
                        ),
                      ),
                      onPressed: () => show(context),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            // Only the large face needs to animate while the
                            // tablet is waiting for a choice.
                            child: TickerMode(
                              enabled: false,
                              child: AspectRatio(
                                aspectRatio: 1.8,
                                child: image,
                              ),
                            ),
                          ),
                          SizedBox(height: tablet ? 12 : 8),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style:
                                (tablet
                                        ? theme.textTheme.headlineSmall
                                        : theme.textTheme.titleMedium)
                                    ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  );
                }

                Widget pair(Widget a, Widget b) => IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      a,
                      SizedBox(width: gap),
                      b,
                    ],
                  ),
                );
                final options = Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    pair(
                      choice(
                        t.day.title,
                        DayScene(
                          task: DayTask.shoes,
                          face: face,
                          look: robot.plus.look,
                        ),
                        openMyDay,
                      ),
                      choice(
                        t.board.open,
                        _BoardCover(light: !config.isDarkTheme),
                        openCommunicationBoard,
                      ),
                    ),
                    SizedBox(height: gap),
                    pair(
                      choice(
                        t.stories.title,
                        StoryScene(
                          story: FeelingStory.wings,
                          face: face,
                          thumbnail: true,
                        ),
                        openPlay,
                      ),
                      choice(
                        t.family.teddy,
                        TeddyScene(config: config, look: robot.plus.look),
                        openTeddy,
                      ),
                    ),
                  ],
                );
                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(gap, 8, gap, gap),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide ? 1240 : 740),
                      child: wide
                          ? Row(
                              children: [
                                Expanded(flex: 4, child: hello),
                                SizedBox(width: gap * 2),
                                Expanded(flex: 6, child: options),
                              ],
                            )
                          : Column(
                              children: [
                                hello,
                                SizedBox(height: gap * 1.5),
                                options,
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardCover extends StatelessWidget {
  const _BoardCover({required this.light});
  final bool light;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      child: Column(
        children: [
          for (final row in const [
            [BoardWord.happy, BoardWord.water, BoardWord.hug],
            [BoardWord.play, BoardWord.food, BoardWord.music],
          ])
            Row(
              children: [
                for (final word in row)
                  Container(
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: word.tint.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: CustomPaint(
                      size: const Size.square(60),
                      painter: BoardPicture(word, light: light),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
