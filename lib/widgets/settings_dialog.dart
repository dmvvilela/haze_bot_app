import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/robot_config.dart';
import '../services/haze_brain.dart';
import 'adult.dart';
import 'app_icon_picker.dart';
import 'feedback_settings.dart';

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RobotFaceCubit, RobotFaceState>(
      builder: (context, state) {
        final showVoicePicker =
            !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.iOS &&
            state.ttsVoiceOptions.length > 1;
        return AlertDialog(
          title: Text(t.ui.settings),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppIconPicker(),
                  _SectionHeader(
                    icon: Icons.auto_awesome,
                    title: 'AI Brain',
                    subtitle: _brainStatusText(state),
                  ),
                  if (state.brainStatus == BrainStatus.downloading) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: state.downloadProgress > 0
                          ? state.downloadProgress / 100
                          : null,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _brainActions(context, state),
                    ),
                  ),
                  const Divider(height: 32),
                  _SectionHeader(
                    icon: Icons.tune,
                    title: t.ui.voiceAndLanguage,
                    subtitle: t.ui.voiceHint,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<HazePersonality>(
                    initialValue: state.personality,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Haze mood'),
                    items: HazePersonality.values
                        .map(
                          (personality) => DropdownMenuItem(
                            value: personality,
                            child: Text(personality.displayName),
                          ),
                        )
                        .toList(),
                    onChanged: (personality) {
                      if (personality != null) {
                        context.read<RobotFaceCubit>().setPersonality(
                          personality,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: state.config.language,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t.ui.language),
                    items: const [
                      DropdownMenuItem(value: 'en-US', child: Text('English')),
                      DropdownMenuItem(
                        value: 'pt-BR',
                        child: Text('Português'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        context.read<RobotFaceCubit>().updateLanguage(value);
                        if (value == 'pt-BR') {
                          LocaleSettings.setLocaleSync(AppLocale.pt);
                        } else {
                          LocaleSettings.setLocaleSync(AppLocale.en);
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.home.gentleMotion),
                    subtitle: Text(t.home.gentleMotionHint),
                    value: state.config.gentleMotion,
                    onChanged: context.read<RobotFaceCubit>().setGentleMotion,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.family.sounds),
                    subtitle: Text(t.family.mainHint),
                    value: state.config.soundEnabled,
                    onChanged: (_) =>
                        context.read<RobotFaceCubit>().toggleSound(),
                  ),
                  const FeedbackSettings(),
                  TextButton.icon(
                    icon: const Icon(Icons.privacy_tip_outlined),
                    label: Text(t.planner.privacy),
                    onPressed: () => openAdultLink(context, privacyUrl),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.bedtime_off_outlined),
                    title: Text(t.ui.never_sleep),
                    subtitle: Text(t.ui.never_sleep_description),
                    value: state.config.neverSleep,
                    onChanged: context.read<RobotFaceCubit>().setNeverSleep,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.ui.speech_enabled),
                    subtitle: Text(t.ui.speech_description),
                    value: state.config.speechEnabled,
                    onChanged: (_) =>
                        context.read<RobotFaceCubit>().toggleSpeech(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.ui.hazeVoice),
                    subtitle: Text(t.ui.hazeVoiceHint),
                    value: state.config.robotVoiceEnabled,
                    onChanged: (_) =>
                        context.read<RobotFaceCubit>().toggleRobotVoice(),
                  ),
                  if (state.config.robotVoiceEnabled)
                    _VoicePreview(
                      label: t.ui.previewHaze,
                      play: context.read<RobotFaceCubit>().previewHazeVoice,
                      highlighted: true,
                    )
                  else if (state.config.speechEnabled) ...[
                    Text(
                      t.ui.otherVoices,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 10),
                    _VoiceGroup(
                      label: t.ui.femaleVoices,
                      voices: HazeVoice.values
                          .where((voice) => !voice.isMale)
                          .toList(),
                      selected: state.config.hazeVoice,
                      onSelected: context
                          .read<RobotFaceCubit>()
                          .updateHazeVoice,
                    ),
                    const SizedBox(height: 10),
                    _VoiceGroup(
                      label: t.ui.maleVoices,
                      voices: HazeVoice.values
                          .where((voice) => voice.isMale)
                          .toList(),
                      selected: state.config.hazeVoice,
                      onSelected: context
                          .read<RobotFaceCubit>()
                          .updateHazeVoice,
                    ),
                    _VoicePreview(
                      label: state.config.language.startsWith('pt')
                          ? 'Ouvir reação gravada'
                          : 'Preview reaction clip',
                      play: context.read<RobotFaceCubit>().previewReactionVoice,
                    ),
                    const SizedBox(height: 6),
                  ],
                  const Divider(height: 32),
                  Text(
                    t.ui.deviceVoice,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t.ui.deviceVoiceHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  if (showVoicePicker) ...[
                    DropdownButtonFormField<String>(
                      key: ValueKey(
                        state.selectedTtsVoiceId ??
                            RobotFaceCubit.automaticVoiceId,
                      ),
                      initialValue:
                          state.selectedTtsVoiceId ??
                          RobotFaceCubit.automaticVoiceId,
                      decoration: InputDecoration(labelText: t.ui.deviceVoice),
                      items: [
                        const DropdownMenuItem(
                          value: RobotFaceCubit.automaticVoiceId,
                          child: Text('Automatic'),
                        ),
                        ...state.ttsVoiceOptions.map(
                          (voice) => DropdownMenuItem(
                            value: voice.id,
                            child: Text(
                              voice.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (voiceId) =>
                          context.read<RobotFaceCubit>().setTtsVoice(voiceId),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _VoicePreview(
                    label: t.ui.testDeviceVoice,
                    play: context.read<RobotFaceCubit>().previewVoice,
                  ),
                  const SizedBox(height: 16),
                  _SliderField(
                    label: t.ui.speech_rate,
                    value: state.config.speechRate,
                    min: 0.1,
                    max: 2.0,
                    divisions: 19,
                    onChanged: (value) =>
                        context.read<RobotFaceCubit>().updateSpeechRate(value),
                  ),
                  const SizedBox(height: 12),
                  _SliderField(
                    label: t.ui.speech_pitch,
                    value: state.config.speechPitch,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    onChanged: (value) =>
                        context.read<RobotFaceCubit>().updateSpeechPitch(value),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.home.done),
            ),
          ],
        );
      },
    );
  }

  String _brainStatusText(RobotFaceState state) {
    if (state.aiConsent == AiConsent.declined) {
      return 'Using built-in replies. Nothing downloads.';
    }
    if (state.aiConsent == AiConsent.unknown) {
      return 'Optional. Enable it to chat locally on this phone.';
    }
    return switch (state.brainStatus) {
      BrainStatus.idle => 'Enabled. Haze will wake it on first use.',
      BrainStatus.downloading =>
        "Downloading Haze's brain... ${state.downloadProgress}%",
      BrainStatus.preparing => 'Waking Haze up...',
      BrainStatus.ready => 'Ready. Replies run fully offline.',
      BrainStatus.unavailable =>
        "Couldn't load. Haze is using built-in replies for now.",
    };
  }

  List<Widget> _brainActions(BuildContext context, RobotFaceState state) {
    final cubit = context.read<RobotFaceCubit>();
    final busy =
        state.brainStatus == BrainStatus.downloading ||
        state.brainStatus == BrainStatus.preparing;

    if (busy) return const [];

    final actions = <Widget>[];
    if (state.aiConsent != AiConsent.granted ||
        state.brainStatus == BrainStatus.unavailable) {
      actions.add(
        FilledButton.tonalIcon(
          onPressed: () async {
            if (await askAdult(context) && context.mounted) {
              await cubit.grantAiConsent();
            }
          },
          icon: Icon(
            state.brainStatus == BrainStatus.unavailable
                ? Icons.refresh
                : Icons.download,
          ),
          label: Text(
            state.brainStatus == BrainStatus.unavailable ? 'Retry' : 'Enable',
          ),
        ),
      );
    }
    if (state.aiConsent == AiConsent.granted) {
      actions.add(
        TextButton.icon(
          onPressed: cubit.declineAiConsent,
          icon: const Icon(Icons.wifi_off),
          label: const Text('Use built-in replies'),
        ),
      );
    }
    return actions;
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: colors.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _VoicePreview extends StatefulWidget {
  const _VoicePreview({
    required this.label,
    required this.play,
    this.highlighted = false,
  });

  final String label;
  final Future<void> Function() play;
  final bool highlighted;

  @override
  State<_VoicePreview> createState() => _VoicePreviewState();
}

class _VoicePreviewState extends State<_VoicePreview> {
  bool _playing = false;

  Future<void> _play() async {
    setState(() => _playing = true);
    try {
      await widget.play();
    } finally {
      if (mounted) setState(() => _playing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    final onPressed = _playing ? robot.stopSpeaking : _play;
    final icon = Icon(_playing ? Icons.stop_rounded : Icons.volume_up_rounded);
    final label = Text(_playing ? t.board.stopVoice : widget.label);
    return PopScope<void>(
      onPopInvokedWithResult: (popped, _) {
        if (popped && _playing) robot.stopSpeaking();
      },
      child: Align(
        alignment: Alignment.centerLeft,
        child: widget.highlighted
            ? FilledButton.tonalIcon(
                onPressed: onPressed,
                icon: icon,
                label: label,
              )
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: icon,
                label: label,
              ),
      ),
    );
  }
}

class _VoiceGroup extends StatelessWidget {
  final String label;
  final List<HazeVoice> voices;
  final HazeVoice selected;
  final ValueChanged<HazeVoice> onSelected;

  const _VoiceGroup({
    required this.label,
    required this.voices,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final voice in voices)
              ChoiceChip(
                label: Text(voice.displayName),
                selected: voice == selected,
                onSelected: (_) => onSelected(voice),
              ),
          ],
        ),
      ],
    );
  }
}

class _SliderField extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _SliderField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text(value.toStringAsFixed(1)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
