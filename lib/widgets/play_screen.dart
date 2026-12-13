import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/feelings_game_cubit.dart';
import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/feeling_story.dart';
import '../theme/haze_theme.dart';
import 'communication_board.dart';
import 'feelings_game_screen.dart';
import 'story_reader.dart';
import 'story_scene.dart';
import 'teddy.dart';

Future<void> openPlay(BuildContext context) async {
  FocusScope.of(context).unfocus();
  final robot = context.read<RobotFaceCubit>();
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) =>
          BlocProvider.value(value: robot, child: const PlayScreen()),
    ),
  );
}

/// Open the scored face game only on explicit selection. Story choices never
/// create a game cubit, pin Haze's mood or count as guesses.
class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  Future<void> _read(BuildContext context, FeelingStory story) async {
    final robot = context.read<RobotFaceCubit>();
    robot.enterBoard();
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: robot,
            child: StoryReader(story: story),
          ),
        ),
      );
    } finally {
      robot.leaveBoard();
    }
  }

  void _guess(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: robot),
            BlocProvider(create: (_) => FeelingsGameCubit(robot)),
          ],
          child: const FeelingsGameScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = context.select((RobotFaceCubit c) => c.state.config);
    return Theme(
      data: HazeTheme.of(config.isDarkTheme),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final colors = theme.colorScheme;
          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: Text(t.home.play),
              actions: [
                IconButton(
                  tooltip: t.board.open,
                  onPressed: () => openCommunicationBoard(context),
                  icon: const Icon(Icons.grid_view_rounded),
                ),
              ],
            ),
            body: SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 740),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_stories_rounded,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              t.stories.title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (final story in FeelingStory.values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OutlinedButton(
                            onPressed: () => _read(context, story),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.onSurface,
                              backgroundColor: colors.surface,
                              enableFeedback: false,
                              padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: LayoutBuilder(
                              builder: (context, size) {
                                final large =
                                    MediaQuery.textScalerOf(context).scale(16) >
                                    23;
                                final cover = StoryScene(
                                  story: story,
                                  face: RobotFaceState(
                                    config: config.copyWith(
                                      expression: story.expression,
                                    ),
                                  ),
                                  thumbnail: true,
                                );
                                final titleStyle = size.maxWidth >= 570
                                    ? theme.textTheme.titleLarge
                                    : theme.textTheme.titleMedium;
                                final label = Text(
                                  story.title.text(config.language),
                                  style: titleStyle?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                );
                                if (large && size.maxWidth < 400) {
                                  return Column(
                                    children: [
                                      SizedBox(width: 180, child: cover),
                                      const SizedBox(height: 8),
                                      label,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    SizedBox(
                                      width: size.maxWidth * .47,
                                      child: cover,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: label),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: colors.primary,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      FilledButton.tonalIcon(
                        onPressed: () => openTeddy(context),
                        style: FilledButton.styleFrom(enableFeedback: false),
                        icon: const Icon(Icons.favorite_rounded),
                        label: Text(t.family.teddy),
                      ),
                      if (!context.read<RobotFaceCubit>().inKidsMode) ...[
                        const Divider(height: 28),
                        OutlinedButton(
                          onPressed: () => _guess(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.onSurface,
                            backgroundColor: colors.surface,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.emoji_emotions_outlined,
                                color: colors.primary,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.game.play,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Text(
                                      t.stories.faces,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: colors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
