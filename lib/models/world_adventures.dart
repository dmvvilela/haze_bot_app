part of 'haze_world.dart';

const _achoo = 3.75;
double _repairAt(int i) => 7.3 + i * WorldLife._spacing;

/// Poses are sampled from the same clock as the contact sounds. None of
/// these scenes schedules work or needs a child to finish it.
extension WorldAdventures on WorldLife {
  bool get dozing => moment == WorldMoment.nap;
  double get nap => _pose(WorldMoment.nap, 2.25);
  bool get asleep => dozing && age >= 2.25 && age < 11.75;
  double get napHop => 7 * math.sin(nap * math.pi) * math.sin(age * 9).abs();
  double get wiggle =>
      asleep && !still ? math.sin(_ease(2.65, 4.15) * 2 * math.pi).abs() : 0;
  double get breath => asleep && !still ? .045 * math.sin(age * 2.6) : 0;

  bool get following => moment == WorldMoment.butterfly;
  double get reach => following ? _ease(.4, 1.25) - _ease(1.55, 2.45) : 0;
  double get inhale => following ? _ease(2.9, 3.62) - _ease(3.62, _achoo) : 0;
  double get sneeze =>
      following ? _ease(3.62, _achoo) - _ease(_achoo, 4.12) : 0;
  double get puff => following ? _ease(_achoo, 4.46) : 0;
  double get landing => following ? _ease(0, 2.4) - _ease(_achoo, 6.7) : 0;
  Offset get butterfly {
    final flutter = Offset(9 * math.sin(time * 1.5), 8 * math.cos(time * 2));
    final start = layout.flower + flutter - const Offset(0, 48);
    if (!following) return start;
    final nose = face + Offset(0, dip + 7);
    // Sweep by the outstretched hand, then blow away over the antenna.
    if (age < _achoo) {
      return Offset.lerp(start, nose, landing)! -
          const Offset(78, 60) * math.sin(landing * math.pi);
    }
    final escape = .48 * _ease(_achoo, 4.32) + .52 * _ease(4.32, 6.7);
    final high = face + const Offset(79, -103);
    if (escape < .48) return Offset.lerp(nose, high, escape / .48)!;
    final back = (escape - .48) / .52;
    return Offset.lerp(high, start, back)! -
        const Offset(131, 56) * math.sin(back * math.pi);
  }

  // Pingo wears the star home, then brings it back and tosses it on top.
  bool get building => moment == WorldMoment.blocks;
  double get approach =>
      _ease(2.5, 4.25) -
      _ease(5.45, 6.8) +
      _ease(7.35, 9.5) -
      _ease(10.55, 12.65);
  double get bump => building
      ? _ease(3.7, 4.3) - _ease(4.3, 4.8) + _ease(9.22, 9.6) - _ease(9.6, 9.88)
      : 0;
  Offset get tower => layout.feet + const Offset(96, -10);
  double get blockSize => 1 - _ease(12.1, 12.95);
  double stack(int i) => _ease(
    i * WorldLife._spacing,
    i * WorldLife._spacing + WorldLife._stackTime,
  );
  double fall(int i) => _ease(4.12 + .062 * i, WorldLife._topple + .17 * i);
  double repair(int i) =>
      _ease(_repairAt(i), _repairAt(i) + WorldLife._stackTime);

  Offset block(int i) {
    final lift = stack(i);
    final drop = fall(i);
    final rebuild = repair(i);
    final base = tower - Offset(0, i * 23.0);
    final start = layout.feet + const Offset(66, -20);
    final placed =
        Offset.lerp(start, base, lift)! -
        Offset(0, math.sin(lift * math.pi) * 24);
    // Pingo's crown is 72 units above his paws. Nest the bottom of the
    // 23-unit block just inside the fur, including when his nose dips.
    final end = i == 3
        ? Offset(dogX - 30 - 9 * bump, layout.dog.dy - 83 + 6 * bump)
        : tower + Offset(26.0 * i - 27, 6);
    final fallen =
        Offset.lerp(placed, end, drop)! -
        Offset(0, math.sin(drop * math.pi) * (i == 3 ? 51 : 9));
    return Offset.lerp(fallen, base, rebuild)! -
        Offset(0, math.sin(rebuild * math.pi) * (i == 3 ? 44 : 17));
  }

  Offset get hand {
    const resting = Offset(142, 144);
    final rebuilding = age >= _repairAt(0);
    final start = rebuilding ? _repairAt(0) : 0;
    final index = ((age - start) / WorldLife._spacing).floor();
    if (index > (rebuilding ? 2 : 3)) return resting;
    final lift = rebuilding ? repair(index) : stack(index);
    final at = start + index * WorldLife._spacing;
    final follow =
        _ease(at, at + .13) - _ease(at + .55, at + WorldLife._spacing);
    return Offset.lerp(
      resting,
      block(index) - layout.feet + Offset(84, 176 + lift * 5),
      follow,
    )!;
  }
}

const _plop = 1.55;
const _bite = 3.85;
const _peek = 6.1;

extension PondAdventure on WorldLife {
  bool get fishing => moment == WorldMoment.fishing;
  double get rod => _pose(WorldMoment.fishing, .69);
  double get tug => fishing ? _ease(3.29, _bite) - _ease(_bite, 4.48) : 0;
  double get _haul => _ease(_bite, 4.86);
  double get boot => _ease(_bite, 4.27) * rod;
  double get frog => _ease(_peek, _peek + .39) - _ease(7.8, 8.27);
  double get ripple =>
      age < _bite ? _ease(_plop, _plop + .68) : _ease(_bite, _bite + .77);
  double get sway => still
      ? 0
      : .25 * math.sin((age - 4.8) * 5) * _haul * (1 - _ease(4.9, 6.95));
  Offset get water =>
      layout.duck + Offset(-.15 * layout.w, .04 * (layout.h - layout.lawn));
  Offset get grip =>
      feet + Offset(47 + 16 * rod, -32 - 14 * rod + 9 * tug - 9 * _haul * rod);
  Offset get tip {
    final angle = -1.29 + .73 * _ease(.5, 1.15) + .26 * tug - .63 * _haul;
    // Keep the line clear of Pingo's face in portrait. Cast higher when
    // space is tight, keeping the length of the pole constant.
    final space = (dogX - grip.dx - 80) / 111;
    final limit = -math.acos(space.clamp(0.0, 1.0));
    return grip + Offset.fromDirection(math.min(angle, limit), 111 * rod);
  }

  Offset get bobber {
    final cast = _ease(.68, _plop);
    final bob = Offset(0, 2.6 * math.sin(age * 6) + 7 * tug);
    final float =
        Offset.lerp(tip, water + bob, cast)! -
        Offset(0, 43 * math.sin(cast * math.pi));
    return Offset.lerp(
      float,
      tip + Offset(66 * math.sin(sway), 62) * rod,
      _haul,
    )!;
  }
}
