import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/song.dart';
import '../theme/haze_theme.dart';
import 'communication_board.dart';
import 'sing_along.dart';

class SongbookButton extends StatelessWidget {
  const SongbookButton({super.key});

  Future<void> _open(BuildContext context) async {
    final robot = context.read<RobotFaceCubit>();
    if (!robot.offerSongs) return;
    robot.enterBoard();
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              BlocProvider.value(value: robot, child: const _Songbook()),
        ),
      );
    } finally {
      robot.leaveBoard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilledButton.tonal(
      onPressed: () => _open(context),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
        enableFeedback: false,
        backgroundColor: const Color(0xff213259),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              HazeSong.street.cover,
              width: 82,
              height: 64,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.music_note_rounded, color: HazeTheme.gold),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              t.songs.title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _Songbook extends StatelessWidget {
  const _Songbook();

  @override
  Widget build(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    final config = context.select((RobotFaceCubit r) => r.state.config);
    final theme = HazeTheme.of(config.isDarkTheme);
    final songs = HazeSong.forLanguage(config.language);
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.songs.title),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: t.board.open,
              icon: const Icon(Icons.grid_view_rounded),
              onPressed: () => openCommunicationBoard(context),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final wide = bounds.maxWidth >= 900;
              final cards = [
                for (final song in songs)
                  _SongCard(
                    song: song,
                    wide: wide,
                    onTap: !config.soundEnabled
                        ? null
                        : () {
                            robot.stopBoardSpeech();
                            Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: robot,
                                  child: SingAlong(song: song),
                                ),
                              ),
                            );
                          },
                  ),
              ];
              return Align(
                alignment: wide ? Alignment.center : Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 1220 : 670),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 16,
                      children: [
                        if (!config.soundEnabled)
                          Text(
                            t.family.muted,
                            style: theme.textTheme.titleMedium,
                          ),
                        if (wide)
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 18,
                              children: [
                                for (final card in cards) Expanded(child: card),
                              ],
                            ),
                          )
                        else
                          ...cards,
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

class _SongCard extends StatelessWidget {
  const _SongCard({
    required this.song,
    required this.wide,
    required this.onTap,
  });
  final HazeSong song;
  final bool wide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = song.language == 'pt-BR'
        ? t.songs.portuguese
        : t.songs.english;
    final vertical =
        wide ||
        (MediaQuery.sizeOf(context).width < 500 &&
            MediaQuery.textScalerOf(context).scale(16) > 22);
    final title = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          song.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            height: 1.14,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$language  ·  ${song.durationLabel}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        song.cover,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
    return Material(
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(24),
      ),
      child: InkWell(
        enableFeedback: false,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (vertical) AspectRatio(aspectRatio: 16 / 9, child: image),
              Padding(
                padding: vertical
                    ? const EdgeInsets.fromLTRB(8, 16, 4, 10)
                    : EdgeInsets.zero,
                child: Row(
                  spacing: 12,
                  children: [
                    if (!vertical)
                      Expanded(
                        flex: 4,
                        child: AspectRatio(
                          aspectRatio: MediaQuery.sizeOf(context).width < 500
                              ? 1
                              : 1.55,
                          child: image,
                        ),
                      ),
                    Expanded(flex: 5, child: title),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
