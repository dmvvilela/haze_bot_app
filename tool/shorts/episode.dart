import 'dart:math' as math;
import 'dart:ui';

import 'package:haze_bot_app/models/haze_world.dart';

typedef Json = Map<String, dynamic>;
const fps = 30;
const locales = ['en', 'pt-BR'];

int frames(num seconds) => (seconds * fps).round();

class Episode {
  Episode(Json data)
    : shots = (data['shots'] as List).map((s) => Shot(s as Json)).toList(),
      night = data['night'] as bool? ?? false,
      titles = (data['titles'] as List? ?? []).cast<Json>(),
      sounds = (data['sounds'] as List? ?? []).cast<Json>() {
    if (shots.isEmpty) throw const FormatException('Provide at least one shot');
    for (final title in titles) {
      final start = frames(title['in']);
      final end = frames(title['out']);
      if (start < 0 || start >= end || end > length) {
        throw FormatException('Title outside the cut: $title');
      }
      if (title['style'] != 'brand') {
        for (final lang in locales) {
          if ((title[lang] as String? ?? '').trim().isEmpty) {
            throw FormatException('Missing $lang title: $title');
          }
        }
      }
    }
    for (final sound in sounds) {
      if (sound['at'] < 0 || sound['at'] >= length / fps) {
        throw FormatException('Sound outside the cut: $sound');
      }
    }
  }
  final List<Shot> shots;
  final bool night;
  final List<Json> titles;
  final List<Json> sounds;
  int get length => shots.fold(0, (n, s) => n + s.length);
}

/// Coordinates are in the fixed garden, never in output pixels.
final garden = WorldLayout(const Size(500, 520));

enum Focus {
  garden,
  bear,
  dog,
  face,
  feet,
  ball,
  butterfly,
  duck,
  tower,
  bobber,
}

class Shot {
  Shot(Json data)
    : moment = WorldMoment.values.byName(data['action']),
      start = (data['from'] as num? ?? 0).toDouble(),
      length = frames(data['seconds']),
      hold = frames(data['hold'] ?? 0),
      end = (data['to'] as num?)?.toDouble(),
      follow = Focus.values.byName(data['follow'] ?? 'garden'),
      camera = _camera(data['camera']),
      pan = _camera(data['pan'] ?? data['camera']),
      carry = data['carryTo'] as String?,
      dogShift = (data['dogShift'] as num? ?? 0).toDouble(),
      pingo = data['pingo'] as bool? ?? true,
      button = data['button'] as bool? ?? false,
      contacts = data['contacts'] as bool? ?? true {
    if (start < 0 ||
        length < 1 ||
        hold < 0 ||
        hold >= length ||
        (end != null && end! <= start)) {
      throw FormatException('Invalid shot timing: $data');
    }
    if (!pingo && (follow == Focus.dog || carry == 'pingo')) {
      throw const FormatException('Pingo is off camera in this shot');
    }
    if (button && moment != WorldMoment.butterfly) {
      throw const FormatException('The nose button needs a butterfly landing');
    }
    if (carry != null && !['pingo', 'swing', 'haze', 'lawn'].contains(carry)) {
      throw FormatException('Invalid Teddy destination: $carry');
    }
  }

  final WorldMoment moment;
  final double start;
  final double? end;
  final int length, hold;
  final Focus follow;
  final Rect camera, pan;
  final String? carry;
  final bool contacts, pingo, button;
  final double dogShift;

  int get moving => length - hold;
  double get step =>
      end == null ? 1 / fps : (end! - start) / math.max(1, moving - 1);

  static Rect _camera(List<dynamic> values) {
    final [num x, num y, num width] = values;
    if (width <= 0 || width * 16 / 9 > garden.h) {
      throw FormatException('Camera width must fit inside the garden: $width');
    }
    return Rect.fromCenter(
      center: Offset(x.toDouble(), y.toDouble()),
      width: width.toDouble(),
      height: width * 16 / 9,
    );
  }

  Rect view(WorldLife life, double progress) {
    final focus = switch (follow) {
      Focus.garden => Offset.zero,
      Focus.bear => life.bear,
      Focus.dog => Offset(life.dogX, garden.dog.dy - life.dogLift),
      Focus.face => life.face,
      Focus.feet => life.feet,
      Focus.ball => life.ball,
      Focus.butterfly => life.butterfly,
      Focus.duck => garden.duck,
      Focus.tower => life.tower,
      Focus.bobber => life.bobber,
    };
    final rect = Rect.lerp(camera, pan, progress)!.shift(focus);
    return Offset(
          rect.left.clamp(0, garden.w - rect.width),
          rect.top.clamp(0, garden.h - rect.height),
        ) &
        rect.size;
  }

  void moveTeddy(WorldLife life, Offset origin, double progress) {
    final destination = switch (carry) {
      'pingo' => garden.dog - const Offset(22, 37),
      'haze' => garden.face,
      'swing' => garden.swing - const Offset(0, 29),
      _ => garden.teddy,
    };
    final at =
        Offset.lerp(origin, destination, progress)! -
        Offset(0, 44 * math.sin(math.pi * progress));
    life.moveBear(at - life.bear);
  }
}
