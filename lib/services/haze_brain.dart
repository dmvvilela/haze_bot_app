import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

import '../aurea/aurea_companion.dart';

/// Lifecycle of the on-device model, surfaced to the UI.
enum BrainStatus { idle, downloading, preparing, ready, unavailable }

/// Whether the user has agreed to download + use Haze's on-device AI brain.
/// `unknown` until they're asked; the model download only ever starts on
/// `granted`. `declined` keeps Haze on its built-in canned lines.
enum AiConsent { unknown, granted, declined }

/// Haze's voice affects wording; Aurea owns the internal response.
enum HazePersonality { playful, sarcastic, sleepy, zen, meditative }

extension HazePersonalityX on HazePersonality {
  String get displayName => switch (this) {
    HazePersonality.playful => 'Playful',
    HazePersonality.sarcastic => 'Sarcastic',
    HazePersonality.sleepy => 'Sleepy',
    HazePersonality.zen => 'Zen',
    HazePersonality.meditative => 'Meditative',
  };

  /// One line injected into the system prompt to set Haze's tone.
  String get voice => switch (this) {
    HazePersonality.playful =>
      'You like gentle robot jokes when the person is in a playful mood.',
    HazePersonality.sarcastic =>
      'You are dry and lovingly sarcastic — you tease and quip, but you clearly care.',
    HazePersonality.sleepy =>
      'You are drowsy and cozy, speaking softly and slowly like you are half asleep.',
    HazePersonality.zen =>
      'You are calm, gentle and mindful, like a tiny robot monk who soothes and reassures.',
    HazePersonality.meditative =>
      'You are soft, slow and meditative, helping the user breathe, settle and rest with sleepy little zzz energy.',
  };
}

/// Haze's on-device "brain", backed by LiteRT-LM (Gemma 3 1B, local).
///
/// No server and no API key at runtime — the model file is downloaded once on
/// first use and then runs fully offline. Whenever the model is unavailable
/// (not downloaded yet, unsupported device, parse failure), conservative local
/// cues and contextual built-in replies keep the companion usable.
class HazeBrain {
  HazeBrain({String? modelUrl, Future<String> Function(String)? generate})
    : _modelUrl = modelUrl,
      _generateOverride = generate,
      _localFile = null,
      _voicePreview = false;

  /// A preinstalled bundle for offline device qualification. Voice remains
  /// opt-in at this entry point and never changes the app's default download.
  HazeBrain.fromLocalFile(String path, {bool voicePreview = false})
    : _localFile = path,
      _voicePreview = voicePreview,
      _modelUrl = null,
      _generateOverride = null;

  final String? _localFile;
  final bool _voicePreview;

  // Pinned, public redistribution of the upstream Gemma 3 IT int4 bundle.
  // Verify the upstream digest before opening weights obtained from any host.
  static const _modelFile = 'gemma3-1b-it-int4.litertlm';
  static const _smallModelBytes = 584417280;
  static const _smallModelSha256 =
      '1325ae366d31950f137c9c357b9fa89448b176d76998180c08ceaca78bba98be';
  static const _downloadUrl = String.fromEnvironment(
    'HAZE_MODEL_URL',
    defaultValue:
        'https://huggingface.co/MiCkSoftware/Gemma3-1B-IT-LiteRT/resolve/'
        'e508041913dc52b6f5be33fc693bf0abf04659ac/$_modelFile',
  );
  final Future<String> Function(String)? _generateOverride;
  final String? _modelUrl;

  InferenceModel? _model;
  static Future<void> initialize() =>
      FlutterEdgeAi.initialize(inferenceEngines: [LiteRtLmEngine()]);

  static bool get hasInstalledBrain {
    return switch (FlutterEdgeAiPlugin
        .instance
        .modelManager
        .activeInferenceModel) {
      InferenceModelSpec(
        fileType: ModelFileType.litertlm,
        name: 'gemma3-1b-it-int4',
      ) =>
        true,
      _ => false,
    };
  }

  // Seven one-digit ratings keep a small model from spending its output
  // budget spelling field names or emitting long fractional numbers.
  static final _appraisalFormat = ResponseFormat.jsonSchema({
    'type': 'object',
    'properties': {
      'scores': {
        'type': 'array',
        'items': {
          'type': 'integer',
          'enum': [0, 1, 2, 3, 4],
        },
        'minItems': AureaAppraisal.dimensions.length,
        'maxItems': AureaAppraisal.dimensions.length,
      },
    },
    'required': ['scores'],
    'additionalProperties': false,
  });

  Future<void>? _readyFuture;

  BrainStatus status = BrainStatus.idle;
  int downloadProgress = 0; // 0..100

  HazePersonality _personality = HazePersonality.playful;
  String _lastExchange = '';

  bool get isReady =>
      _generateOverride != null ||
      (status == BrainStatus.ready && _model != null);

  /// Ensure the model is downloaded and loaded. Safe to call repeatedly:
  /// the work runs once and concurrent callers await the same future.
  Future<void> ensureReady({void Function(BrainStatus, int)? onUpdate}) {
    if (_generateOverride != null) {
      status = BrainStatus.ready;
      onUpdate?.call(status, 100);
      return Future.value();
    }
    return _readyFuture ??= _prepare(onUpdate).catchError((Object e) {
      debugPrint('HazeBrain: failed to prepare model: $e');
      status = BrainStatus.unavailable;
      onUpdate?.call(status, downloadProgress);
      _readyFuture = null; // allow a later retry
    });
  }

  Future<void> _prepare(void Function(BrainStatus, int)? onUpdate) async {
    // 1) Make sure the model file is installed and active. install() is
    //    idempotent: it skips the download if the file is already present, and
    //    it repairs the "installed but not active" case before loading.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      const channel = MethodChannel('haze/litert');
      if (await channel.invokeMethod<bool>('isSupported') != true) {
        throw UnsupportedError(
          'LiteRT-LM requires 64-bit ARM and Android 11 or later.',
        );
      }
    }
    final hadActiveModel = hasInstalledBrain;
    if (!hadActiveModel) {
      status = BrainStatus.downloading;
      onUpdate?.call(status, 0);
    }
    final install = FlutterEdgeAi.installModel(
      modelType: _voicePreview ? ModelType.gemma4 : ModelType.gemmaIt,
      fileType: ModelFileType.litertlm,
    );
    final source = _localFile == null
        ? install.fromNetwork(
            _modelUrl ?? _downloadUrl,
            filename: _modelFile,
            expectedSize: _smallModelBytes,
          )
        : install.fromFile(_localFile);
    await source.withProgress((p) {
      downloadProgress = p;
      onUpdate?.call(BrainStatus.downloading, p);
    }).install();

    // The model stays resident. Each pass owns its conversation and schema.
    status = BrainStatus.preparing;
    downloadProgress = 100;
    onUpdate?.call(status, 100);

    if (_localFile == null && !kIsWeb) await _verifySmallModel();
    _model = await FlutterEdgeAi.getActiveModel(
      maxTokens: _voicePreview ? 2048 : 1024,
      // Avoid compiling a large OpenCL graph on the first conversation on Android.
      preferredBackend:
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? PreferredBackend.cpu
          : null,
      supportAudio: _voicePreview,
    );
    status = BrainStatus.ready;
    onUpdate?.call(status, 100);
  }

  Future<void> _verifySmallModel() async {
    final file = File(await FlutterEdgeAi.getModelPath(_modelFile));
    final stat = await file.stat();
    final prefs = await SharedPreferences.getInstance();
    const key = 'haze_model_verified_$_smallModelSha256';
    final fingerprint = '${stat.size}:${stat.modified.microsecondsSinceEpoch}';
    if (stat.size == _smallModelBytes && prefs.getString(key) == fingerprint) {
      return;
    }
    // Keep the face and shortcuts responsive during the first file check.
    final digest = defaultTargetPlatform == TargetPlatform.android
        ? await const MethodChannel(
            'haze/litert',
          ).invokeMethod<String>('modelDigest', file.path)
        : await compute(_digestFile, file.path);
    if (digest != _smallModelSha256) {
      await FlutterEdgeAi.uninstallModel('gemma3-1b-it-int4');
      throw const FormatException('Gemma 3 model checksum mismatch');
    }
    await prefs.setString(key, fingerprint);
  }

  static Future<String> _digestFile(String path) async =>
      (await sha256.bind(File(path).openRead()).first).toString();

  Future<String> _generate(
    String prompt, {
    ResponseFormat? format,
    required String instruction,
  }) async {
    if (_generateOverride != null) {
      return _generateOverride('$instruction\n$prompt');
    }
    final model = _model!;
    final chat = await model.openChat(
      systemInstruction: instruction,
      temperature: 0.3,
      responseFormat: format != null && model.refusalFor(format) == null
          ? format
          : null,
      maxOutputTokens: format == null ? 64 : 128,
    );
    try {
      await chat.addQueryChunk(Message.text(text: prompt, isUser: true));
      final response = await chat.generateChatResponse();
      if (response is! TextResponse) {
        throw const FormatException('Expected text');
      }
      return response.token;
    } finally {
      await chat.close();
    }
  }

  /// Decode a recorded utterance locally, then use its text in the same
  /// appraisal and reply path as a typed message.
  Future<String> transcribe(Uint8List wav, {required String language}) async {
    if (!_voicePreview || !isReady) {
      throw StateError('Audio model is not ready');
    }
    final chat = await _model!.openChat(
      supportAudio: true,
      maxOutputTokens: 96,
    );
    try {
      await chat.addQueryChunk(
        Message.withAudio(
          text:
              'Transcribe this $language recording verbatim. Return only the transcript.',
          audioBytes: wav,
          isUser: true,
        ),
      );
      final response = await chat.generateChatResponse();
      if (response is TextResponse && response.token.trim().isNotEmpty) {
        return response.token.trim();
      }
      throw const FormatException('Empty audio transcript');
    } finally {
      await chat.close();
    }
  }

  Future<AureaAppraisal> appraise(
    String userText, {
    bool useModel = true,
  }) async {
    if (!useModel || !isReady) return AureaAppraisal.offline(userText);
    try {
      final raw = await _generate(
        userText,
        format: _appraisalFormat,
        instruction:
            'Rate evidence in the user’s message from 0 (absent) to 4 (strong). '
            'Return a JSON object whose "scores" array contains seven integers in this order: '
            '${AureaAppraisal.dimensions.join(', ')}. '
            'Asking for company shows connection. Respect negation.'
            '${_lastExchange.isEmpty ? '' : '\nPrevious exchange for context: $_lastExchange'}',
      );
      return parseAppraisal(raw);
    } catch (e) {
      debugPrint('HazeBrain appraisal failed: ${e.runtimeType}');
      return AureaAppraisal.offline(userText);
    }
  }

  @visibleForTesting
  AureaAppraisal parseAppraisal(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw const FormatException('Missing appraisal');
    }
    final data = jsonDecode(raw.substring(start, end + 1));
    if (data is Map && data.containsKey('scores')) {
      final scores = data['scores'];
      final dimensions = AureaAppraisal.dimensions;
      if (scores is! List ||
          scores.length != dimensions.length ||
          scores.any((v) => v is! int || v < 0 || v > 4)) {
        throw const FormatException('Invalid situation ratings');
      }
      return AureaAppraisal.fromJson({
        for (var i = 0; i < dimensions.length; i++)
          dimensions[i]: (scores[i] as int) / 4,
      });
    }
    if (data is! Map || !AureaAppraisal.dimensions.any(data.containsKey)) {
      throw const FormatException('Missing situation dimensions');
    }
    return AureaAppraisal.fromJson(data);
  }

  Future<String> respond({
    required String userText,
    required AureaCompanion companion,
    String languageCode = 'en',
    bool useModel = true,
    String? builtInReply,
  }) async {
    final fallback = builtInReply ?? companion.fallback(languageCode);
    if (!useModel || !isReady) return fallback;
    try {
      final pt = languageCode.toLowerCase().startsWith('pt');
      // Round the simulated state for the model. Full precision belongs to the
      // animation and needlessly lengthens the prompt sent to a small decoder.
      final tone = {
        'ingredients': _toneValues(companion.levels),
        'compounds': _toneValues(companion.compounds),
      };
      final instruction = pt
          ? 'Você é Haze, um pequeno robô de companhia. Responda à pessoa em português '
                'do Brasil, com uma ou duas frases naturais. Se ela está cansada ou triste, '
                'responda com calma. Se não souber a resposta, diga que não sabe. '
                'Sua personalidade é ${_personality.name}.'
          : 'You are Haze, a little companion robot. Reply to the person in English '
                'with one or two short sentences. ${_personality.voice} If they are '
                'tired or upset, keep it calm. If unsure, say you don’t know.';
      final raw = await _generate(
        userText,
        instruction:
            '$instruction\n'
            'Internal tone cues for Haze: ${jsonEncode(tone)}. '
            'Never read the cues aloud.'
            '${_lastExchange.isEmpty ? '' : '\nPrevious exchange: $_lastExchange'}',
      );
      final reply = parseReply(raw, fallback: fallback);
      // The offline model has no reference source for physical dimensions.
      // Keep qualitative comparisons, but don't invent a measurement aloud.
      if (_dimensionQuestion.hasMatch(userText) &&
          !_measurement.hasMatch(userText) &&
          _measurement.hasMatch(reply)) {
        return pt
            ? 'Não sei ao certo. Podemos procurar em um livro.'
            : 'I’m not sure. We could look it up in a book.';
      }
      return reply;
    } catch (e) {
      debugPrint('HazeBrain reply failed: ${e.runtimeType}');
      return fallback;
    }
  }

  static final _dimensionQuestion = RegExp(
    r'\b(how (big|tall|wide|long|deep|far|heavy) (is|are)|'
    r'(size|diameter|height|length|width|depth|weight) of|'
    r'qual (é )?(o|a) (tamanho|diâmetro|altura|comprimento|largura|profundidade|peso|distância)|'
    r'quanto (mede|pesa))\b',
    caseSensitive: false,
  );
  static final _measurement = RegExp(
    r'(\d[ -]*|\b[a-zá-ú]+[ -]+)(km|cm|mm|kg|kilomet(er|re)s?|met(er|re)s?|'
    r'miles?|feet|foot|inches|pounds?|kilograms?|milhas?|quilômetros?|metros?|quilos?)\b'
    r'|\d\s*(m|ft|in|lb|g)\b',
    caseSensitive: false,
  );

  /// The caller records only replies that actually reached the user. A late
  /// generation must not overwrite the local response that interrupted it.
  void rememberExchange(String userText, String reply) {
    String excerpt(String text) =>
        text.length > 240 ? text.substring(0, 240) : text;
    _lastExchange = jsonEncode({
      'user': excerpt(userText),
      'haze': excerpt(reply),
    });
  }

  @visibleForTesting
  String parseReply(String raw, {required String fallback}) {
    var text = raw.trim();
    final start = text.indexOf('{');
    if (start >= 0) {
      try {
        final data = jsonDecode(
          text.substring(start, text.lastIndexOf('}') + 1),
        );
        if (data is! Map || data['say'] is! String) return fallback;
        text = (data['say'] as String).trim();
      } catch (_) {
        return fallback;
      }
    }
    text = text
        .replaceFirst(RegExp(r'^\s*\[[a-zA-Z]+\]\s*'), '')
        .replaceAll(RegExp(r'[`*_#]'), '')
        .trim();
    return text.isEmpty || text.length > 600 ? fallback : text;
  }

  /// Drop the one exchange shared between otherwise independent generations.
  Future<void> resetConversation() async {
    _lastExchange = '';
  }

  /// New conversations use the updated voice and start with fresh context.
  Future<void> setPersonality(HazePersonality personality) async {
    if (_personality == personality) return;
    _personality = personality;
    await resetConversation();
  }

  Future<void> dispose() async {
    await _readyFuture;
    final model = _model;
    _model = null;
    _readyFuture = null;
    status = BrainStatus.idle;
    await model?.close();
  }

  Map<String, double> _toneValues(Map<String, double> values) => {
    for (final entry in values.entries)
      entry.key: (entry.value * 10).round() / 10,
  };
}
