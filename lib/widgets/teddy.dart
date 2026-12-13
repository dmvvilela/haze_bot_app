import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../aurea/haze_turn.dart';
import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../services/sound_service.dart';
import '../theme/haze_theme.dart';
import 'communication_board.dart';
import 'day_scene.dart';
import 'teddy_art.dart';

Future<void> openTeddy(BuildContext context) async {
  final robot = context.read<RobotFaceCubit>();
  robot.enterBoard();
  try {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            BlocProvider.value(value: robot, child: const TeddyScreen()),
      ),
    );
  } finally {
    robot.leaveBoard();
  }
}

class TeddyScreen extends StatefulWidget {
  const TeddyScreen({super.key});
  @override
  State<TeddyScreen> createState() => _TeddyScreenState();
}

class _TeddyScreenState extends State<TeddyScreen> {
  int _hugs = 0;
  bool _quiet = false;
  void _hug() {
    context.read<RobotFaceCubit>().playCue(HazeSound.snuggle);
    setState(() {
      _quiet = false;
      _hugs++;
    });
  }

  void _rest() {
    context.read<RobotFaceCubit>().stopBoardSpeech();
    setState(() => _quiet = true);
  }

  @override
  Widget build(BuildContext context) {
    final config = context.select((RobotFaceCubit r) => r.state.config);
    final robot = context.read<RobotFaceCubit>();
    final copy = t.family;
    final theme = HazeTheme.of(config.isDarkTheme);
    final hug = _hugs == 0 || _quiet ? copy.hug : copy.again;
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(copy.teddy),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: t.board.open,
              icon: const Icon(Icons.grid_view_rounded),
              onPressed: () => openCommunicationBoard(context, onPause: _rest),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, size) {
              final tablet = size.maxWidth >= 700 && size.maxHeight >= 540;
              final labelStyle = TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: tablet ? 20 : 16,
              );
              final wide =
                  size.maxWidth >= 720 && size.maxWidth > size.maxHeight;
              final image = _quiet
                  ? DayScene(
                      task: null,
                      face: RobotFaceState(
                        config: config,
                        reaction: HazeReaction.peaceful,
                      ),
                      look: robot.plus.look,
                    )
                  : Semantics(
                      label: hug,
                      button: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _hug,
                        child: TeddyScene(
                          config: config,
                          look: robot.plus.look,
                          hugs: _hugs,
                        ),
                      ),
                    );
              final choices = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _quiet
                          ? copy.together
                          : _hugs == 0
                          ? copy.hello
                          : copy.close,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 26),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      enableFeedback: false,
                      textStyle: labelStyle,
                      padding: const EdgeInsets.all(18),
                    ),
                    onPressed: _hug,
                    icon: const Icon(Icons.favorite_rounded),
                    label: Text(hug),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      enableFeedback: false,
                      textStyle: labelStyle,
                      padding: const EdgeInsets.all(18),
                    ),
                    onPressed: _quiet ? () => Navigator.pop(context) : _rest,
                    icon: Icon(
                      _quiet
                          ? Icons.arrow_back_rounded
                          : Icons.nights_stay_rounded,
                    ),
                    label: Text(_quiet ? t.stories.previous : copy.quiet),
                  ),
                ],
              );
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 1180 : 700),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(flex: 5, child: image),
                              const SizedBox(width: 32),
                              Expanded(flex: 3, child: choices),
                            ],
                          )
                        : Column(
                            children: [
                              image,
                              const SizedBox(height: 28),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 430,
                                ),
                                child: choices,
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
