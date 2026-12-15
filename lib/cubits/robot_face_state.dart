part of 'robot_face_cubit.dart';

@freezed
abstract class RobotFaceState with _$RobotFaceState {
  const factory RobotFaceState({
    @Default(RobotConfig()) RobotConfig config,
    @Default(false) bool isPressed,
    @Default(false) bool isBlinking,
    @Default(true) bool showControls,
    @Default(false) bool isTimerRunning,
    @Default(0) int timerSeconds,
    @Default('') String aiMessage,
    @Default(ReplyAudio.none) ReplyAudio replyAudio,
    @Default(false) bool readingReply,
    @Default('') String chemistryReaction,
    @Default(false) bool isLoadingAI,
    HazeReaction? reaction,
    @Default(false) bool isSpeaking,
    @Default(false) bool showChatComposer,
    @Default(MimicStatus.idle) MimicStatus mimicStatus,
    @Default(false) bool keepScreenAwake,
    @Default(BrainStatus.idle) BrainStatus brainStatus,
    @Default(0) int downloadProgress,
    @Default(AiConsent.unknown) AiConsent aiConsent,
    @Default(HazePersonality.playful) HazePersonality personality,
    @Default([]) List<TtsVoiceOption> ttsVoiceOptions,
    String? selectedTtsVoiceId,

    /// Where the user's finger is on the face (normalized -1..1 from center),
    /// while they're dragging. The eyes follow it; null returns to idle gaze.
    Offset? lookTarget,
  }) = _RobotFaceState;
}
