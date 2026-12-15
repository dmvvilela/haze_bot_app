import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/board_word.dart';

/// Explicit, interruptible read-aloud and a direct way out of every story.
class StoryControls extends StatelessWidget {
  const StoryControls({super.key, required this.narration, required this.end});
  final String? narration;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final robot = context.read<RobotFaceCubit>();
    final speaking = context.select((RobotFaceCubit r) => r.state.isSpeaking);
    final narration = this.narration;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      child: Row(
        children: [
          if (narration != null) ...[
            Expanded(
              child: _Control(
                label: speaking ? t.board.stopVoice : t.stories.listen,
                icon: speaking
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_rounded,
                color: colors.primary,
                onTap: speaking
                    ? robot.stopBoardSpeech
                    : () => robot.readBoardText(narration),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: _Control(
              label: end
                  ? t.stories.library
                  : BoardWord.stop.text(robot.state.config.language).label,
              icon: end
                  ? Icons.auto_stories_rounded
                  : Icons.stop_circle_rounded,
              color: end ? colors.primary : colors.error,
              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      enableFeedback: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      foregroundColor: Theme.of(context).colorScheme.onSurface,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(width: 6),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    ),
  );
}
