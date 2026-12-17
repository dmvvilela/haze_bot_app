import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'robot_config.freezed.dart';
part 'robot_config.g.dart';

@freezed
abstract class RobotConfig with _$RobotConfig {
  const factory RobotConfig({
    @Default(RobotExpression.happy) RobotExpression expression,
    @Default(Colors.cyan) @ColorConverter() Color eyeColor,
    @Default(Colors.pink) @ColorConverter() Color mouthColor,
    @Default(false) bool speechEnabled,
    @Default(true) bool chatVoiceEnabled,
    @Default(false) bool gentleMotion,
    @Default(HazeVoice.compactWit) HazeVoice hazeVoice,
    @Default(true) bool robotVoiceEnabled,
    @Default(true) bool soundEnabled,
    @Default(false) bool playSounds,
    @Default(false) bool worldMusic,
    @Default(false) bool touchFeedback,
    @Default(0.55) double speechRate,
    @Default(0.95) double speechPitch,
    @Default('en-US') String language,
    @Default(true) bool isDarkTheme,
    @Default(false) bool neverSleep,
  }) = _RobotConfig;

  factory RobotConfig.fromJson(Map<String, dynamic> json) =>
      _$RobotConfigFromJson(json);
}

enum RobotExpression {
  happy,
  surprised,
  sleepy,
  excited,
  confused,
  love,
  angry,
  winking,
  sad,
  scared,
}

enum HazeVoice {
  compactWit,
  warmCircuit,
  cheekyUnit,
  maleBrightCircuit,
  maleWarmUnit,
  maleCheekyBot,
}

extension HazeVoiceExtension on HazeVoice {
  bool get isMale => switch (this) {
    HazeVoice.compactWit ||
    HazeVoice.warmCircuit ||
    HazeVoice.cheekyUnit => false,
    HazeVoice.maleBrightCircuit ||
    HazeVoice.maleWarmUnit ||
    HazeVoice.maleCheekyBot => true,
  };

  String get assetId => switch (this) {
    HazeVoice.compactWit => 'compact_wit',
    HazeVoice.warmCircuit => 'warm_circuit',
    HazeVoice.cheekyUnit => 'cheeky_unit',
    HazeVoice.maleBrightCircuit => 'male_bright_circuit',
    HazeVoice.maleWarmUnit => 'male_warm_unit',
    HazeVoice.maleCheekyBot => 'male_cheeky_bot',
  };

  String get displayName => switch (this) {
    HazeVoice.compactWit => 'Compact Wit',
    HazeVoice.warmCircuit => 'Warm Circuit',
    HazeVoice.cheekyUnit => 'Cheeky Unit',
    HazeVoice.maleBrightCircuit => 'Bright Circuit',
    HazeVoice.maleWarmUnit => 'Warm Unit',
    HazeVoice.maleCheekyBot => 'Cheeky Bot',
  };
}

// Custom color converter for Freezed
class ColorConverter implements JsonConverter<Color, int> {
  const ColorConverter();

  @override
  Color fromJson(int json) => Color(json);

  @override
  int toJson(Color object) => object.toARGB32();
}

extension RobotExpressionExtension on RobotExpression {
  String get displayName {
    switch (this) {
      case RobotExpression.happy:
        return 'Happy';
      case RobotExpression.surprised:
        return 'Surprised';
      case RobotExpression.sleepy:
        return 'Sleepy';
      case RobotExpression.excited:
        return 'Excited';
      case RobotExpression.confused:
        return 'Confused';
      case RobotExpression.love:
        return 'Love';
      case RobotExpression.angry:
        return 'Angry';
      case RobotExpression.winking:
        return 'Winking';
      case RobotExpression.sad:
        return 'Sad';
      case RobotExpression.scared:
        return 'Scared';
    }
  }

  String get speechText {
    // This will be replaced with proper translations in the UI layer
    switch (this) {
      case RobotExpression.happy:
        return 'I am so happy!';
      case RobotExpression.surprised:
        return 'Oh wow! That surprised me!';
      case RobotExpression.sleepy:
        return 'I am feeling sleepy...';
      case RobotExpression.excited:
        return 'This is so exciting!';
      case RobotExpression.confused:
        return 'Hmm, I am confused...';
      case RobotExpression.love:
        return 'I love you!';
      case RobotExpression.angry:
        return 'I am not happy about this!';
      case RobotExpression.winking:
        return 'Wink wink!';
      case RobotExpression.sad:
        return 'I feel a little sad...';
      case RobotExpression.scared:
        return 'Eek! That is scary!';
    }
  }
}
