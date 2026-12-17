import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../services/sound_service.dart';

/// The same opt-ins are available at handoff and in the main settings.
class FeedbackSettings extends StatelessWidget {
  const FeedbackSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    final config = context.select((RobotFaceCubit c) => c.state.config);
    final copy = t.family;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(copy.soft),
          subtitle: Text(config.soundEnabled ? copy.softHint : copy.muted),
          value: config.soundEnabled && config.playSounds,
          onChanged: !config.soundEnabled
              ? null
              : (enabled) {
                  robot.setPlaySounds(enabled);
                  if (enabled) robot.sounds.cue(HazeSound.turn);
                },
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.world.music),
          subtitle: Text(config.soundEnabled ? t.world.musicHint : copy.muted),
          value: config.soundEnabled && config.worldMusic,
          onChanged: config.soundEnabled ? robot.setWorldMusic : null,
        ),
        FutureBuilder<bool>(
          future: robot.supportsHaptics,
          builder: (context, snapshot) => snapshot.data == true
              ? SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(copy.touch),
                  subtitle: Text(copy.touchHint),
                  value: config.touchFeedback,
                  onChanged: (enabled) {
                    robot.setTouchFeedback(enabled);
                    if (enabled) robot.touch();
                  },
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
