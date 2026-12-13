import 'adult.dart';
import 'report_reply.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../aurea/haze_turn.dart';
import '../cubits/robot_face_cubit.dart';
import '../services/haze_brain.dart';
import '../theme/haze_theme.dart';
import '../i18n/strings.g.dart';
import 'ai_consent_dialog.dart';
import 'communication_board.dart';

String thinkingStatus(RobotFaceState state) => switch (state.brainStatus) {
  BrainStatus.downloading => t.home.downloading(n: state.downloadProgress),
  BrainStatus.preparing => t.home.waking,
  _ => t.home.thinking,
};

/// Home and Lab both allow familiar messages before asking about a download.
Future<void> sendToHaze(
  BuildContext context,
  TextEditingController controller,
) async {
  final text = controller.text.trim();
  final cubit = context.read<RobotFaceCubit>();
  if (text.isEmpty || cubit.state.isLoadingAI) return;
  FocusScope.of(context).unfocus();
  void send() {
    if (!context.mounted || cubit.isClosed) return;
    controller.clear();
    cubit.talkToHaze(text);
  }

  final openChat =
      HazeTurn.interpret(text, cubit.state.config.language).localReply == null;
  if (openChat && (!await askAdult(context) || !context.mounted)) return;
  if (openChat && cubit.state.aiConsent == AiConsent.unknown) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: AiConsentDialog(onResolved: send),
      ),
    );
  } else {
    send();
  }
}

/// Inline chat composer for talking to Haze without leaving the main face.
class TalkComposer extends StatefulWidget {
  const TalkComposer({super.key, this.keyboardOpen = false});
  final bool keyboardOpen;

  @override
  State<TalkComposer> createState() => _TalkComposerState();
}

class _TalkComposerState extends State<TalkComposer> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RobotFaceCubit, RobotFaceState>(
      builder: (context, state) {
        final unavailable = state.brainStatus == BrainStatus.unavailable;
        final colors = Theme.of(context).colorScheme;
        final cubit = context.read<RobotFaceCubit>();
        final status = state.isLoadingAI
            ? thinkingStatus(state)
            : state.reaction?.label(state.config.language) ?? t.home.chat;

        return HazePanel(
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: t.board.open,
                      icon: Icon(
                        Icons.grid_view_rounded,
                        color: colors.primary,
                      ),
                      onPressed: () => openCommunicationBoard(context),
                    ),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          status,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ),
                    if (state.aiMessage.isNotEmpty && !state.isLoadingAI)
                      IconButton(
                        tooltip: t.planner.report,
                        icon: const Icon(Icons.flag_outlined),
                        onPressed: () => reportReply(context),
                      ),
                    IconButton(
                      tooltip: state.config.chatVoiceEnabled
                          ? t.home.muteChat
                          : t.home.unmuteChat,
                      icon: Icon(
                        state.config.chatVoiceEnabled
                            ? Icons.volume_up_outlined
                            : Icons.volume_off_outlined,
                      ),
                      onPressed: cubit.toggleChatVoice,
                    ),
                    IconButton(
                      tooltip: t.home.close,
                      icon: const Icon(Icons.close),
                      onPressed: context
                          .read<RobotFaceCubit>()
                          .toggleChatComposer,
                    ),
                  ],
                ),
                if (unavailable)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      t.home.fallback,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (!widget.keyboardOpen)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _QuickReactions(state.config.isDarkTheme),
                  ),
                TextField(
                  controller: _controller,
                  enabled: !state.isLoadingAI,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => sendToHaze(context, _controller),
                  decoration: InputDecoration(
                    hintText: t.home.chatHint,
                    isDense: true,
                    suffixIcon: state.isLoadingAI
                        ? const Icon(Icons.more_horiz_rounded)
                        : IconButton(
                            tooltip: t.home.send,
                            icon: const Icon(Icons.send),
                            onPressed: () => sendToHaze(context, _controller),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickReactions extends StatelessWidget {
  const _QuickReactions(this.dark);
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (t.home.hello, Icons.waving_hand_rounded, const Color(0xff70dcd7)),
      (t.home.hug, Icons.favorite_rounded, const Color(0xffff91af)),
      (t.home.proud, Icons.auto_awesome_rounded, const Color(0xffffd174)),
      (t.home.quiet, Icons.nightlight_round, const Color(0xffb9acf9)),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(12) > 15;
        final columns = constraints.maxWidth < 258 || largeText ? 2 : 4;
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (title, icon, tint) in actions)
              SizedBox(
                width: (constraints.maxWidth - 6 * (columns - 1)) / columns,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: tint.withValues(alpha: dark ? .1 : .21),
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () =>
                      context.read<RobotFaceCubit>().talkToHaze(title),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: dark
                            ? tint
                            : Color.lerp(tint, Colors.black, .49),
                        size: 23,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
