import 'dart:math';

import 'package:flutter/material.dart';

import 'sprites.dart';

/// A home-screen game icon with its own little idle loop: the crown glints,
/// the eye blinks, the horse gallops, the fuse fizzes. Every move snaps to
/// whole sprite pixels so the art stays crisp, and colours still come from
/// the active style.
class AnimatedGameIcon extends StatelessWidget {
  const AnimatedGameIcon({
    super.key,
    required this.id,
    required this.sprite,
    required this.clock,
    this.pixel = 5,
    this.phase = 0,
  });

  /// The game id from the registry; picks the animation.
  final String id;
  final Sprite sprite;

  /// A repeating 0..1 animation shared by every tile.
  final Animation<double> clock;
  final double pixel;

  /// Offsets this icon's loop so the tiles don't move in lockstep.
  final double phase;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) {
        final f = _frame(id, sprite, (clock.value + phase) % 1.0);
        return Transform.translate(
          offset: Offset(f.dx * pixel, f.dy * pixel),
          child: Transform.rotate(angle: f.turn, child: PixelSprite(f.sprite, pixel: pixel)),
        );
      },
    );
  }
}

class _Frame {
  const _Frame(this.sprite, {this.dx = 0, this.dy = 0, this.turn = 0});
  final Sprite sprite;

  /// Shift in whole sprite pixels.
  final double dx;
  final double dy;
  final double turn;
}

/// Gentle up-and-down in whole pixels: 0, -1, 0, +... once per loop.
double _bob(double t, {int times = 1}) => (sin(t * 2 * pi * times) * 1.4).roundToDouble().clamp(-1, 1);

_Frame _frame(String id, Sprite s, double t) {
  switch (id) {
    case 'kings_cup':
      // A glint runs along the band now and then.
      final g = ((t - 0.55) / 0.25 * 11).floor();
      final glint = t > 0.55 && t < 0.8 ? s.edit({(g, 3): 'T', (g, 5): 'T'}) : s;
      return _Frame(glint, dy: _bob(t));
    case 'one_of_a_kind':
      // Hops, and tips its head mid-air.
      final hop = t < 0.3 ? -(sin(t / 0.3 * pi) * 2).roundToDouble() : 0.0;
      return _Frame(s, dy: hop, turn: t < 0.3 ? 0.12 * sin(t / 0.3 * pi) : 0);
    case 'charades':
      // Rocks like a phone tilting on a forehead.
      return _Frame(s, turn: (sin(t * 2 * pi) * 4).roundToDouble() * 0.04);
    case 'imposter':
      // Shifty: lenses glint left, then right, while it sidles.
      final left = t < 0.5;
      return _Frame(
        s.edit(left ? {(1, 5): 'W', (6, 5): 'W'} : {(4, 5): 'W', (9, 5): 'W'}),
        dx: (t > 0.2 && t < 0.45) ? -1 : ((t > 0.7 && t < 0.95) ? 1 : 0),
      );
    case 'fishbowl':
      // The fish swims back and forth.
      final x = (sin(t * 2 * pi) * 2.4).round().clamp(-2, 2);
      return _Frame(_shiftFish(s, x));
    case 'dial':
      // The needle sweeps across the wedge.
      final step = (sin(t * 2 * pi) * 1.6).round().clamp(-1, 1);
      return _Frame(_needle(s, step));
    case 'mafia':
      // Stars twinkle around the moon.
      final twinkle = (t * 4).floor() % 2 == 0;
      return _Frame(
        twinkle ? s : s.edit({(10, 0): '.', (8, 2): '.', (9, 1): 'P', (7, 5): 'P'}),
        dy: _bob(t),
      );
    case 'paranoia':
      // Blinks, then looks around.
      if (t > 0.86 && t < 0.92) return const _Frame(_eyeShut);
      final look = t < 0.3 ? 0 : (t < 0.55 ? -1 : (t < 0.8 ? 1 : 0));
      return _Frame(_lookEye(s, look));
    case 'horse_racing':
      // Gallops: legs stretch on every other beat, body bounces.
      final stride = (t * 6).floor() % 2 == 0;
      return _Frame(
        stride ? s : s.edit({(2, 8): '.', (1, 8): 'T', (9, 8): '.', (10, 8): 'T'}),
        dy: stride ? 0 : -1,
      );
    case 'ride_the_bus':
      // Rumbles along, wheels turning.
      final spin = (t * 8).floor() % 2 == 0;
      return _Frame(
        spin ? s : s.edit({(2, 7): 'A', (9, 7): 'A'}),
        dy: (t * 8).floor() % 4 == 0 ? -1 : 0,
        dx: (sin(t * 2 * pi) * 1.2).roundToDouble(),
      );
    case 'hot_potato':
      // Fuse fizzes and the bomb jitters.
      final spark = (t * 10).floor() % 3;
      final sparks = [
        s,
        s.edit({(7, 0): 'A', (9, 0): '.', (8, 1): '.', (7, 1): 'P', (9, 1): 'A'}),
        s.edit({(7, 0): '.', (9, 0): '.', (8, 0): 'A', (8, 1): 'A', (6, 1): 'A'}),
      ];
      final jitter = (t * 10).floor() % 5 == 0 ? ((t * 20).floor().isEven ? 1.0 : -1.0) : 0.0;
      return _Frame(sparks[spark], dx: jitter);
    default:
      return _Frame(s, dy: _bob(t));
  }
}

/// Moves the fish ('A' and its eye 'B') in the water rows by [dx] pixels.
Sprite _shiftFish(Sprite s, int dx) {
  if (dx == 0) return s;
  final rows = [...s.rows];
  for (var y = 0; y < rows.length; y++) {
    final r = rows[y];
    if (!r.contains('A')) continue;
    // Water spans between the outline pixels at each end.
    final inner = r.substring(1, r.length - 1).replaceAll('W', 'S');
    final fish = inner.split('');
    final moved = List.filled(fish.length, 'S');
    for (var x = 0; x < fish.length; x++) {
      if (fish[x] == 'A' || fish[x] == 'B') {
        final nx = (x + dx).clamp(0, fish.length - 1);
        moved[nx] = fish[x];
      }
    }
    rows[y] = r[0] + moved.join() + r[r.length - 1];
  }
  return Sprite(rows);
}

/// Tilts the dial needle one step left (-1) or right (1).
Sprite _needle(Sprite s, int step) {
  if (step == 0) return s;
  final clear = {(6, 2): '.', (6, 3): '.', (6, 4): '.'};
  final tilt = step < 0 ? {(3, 2): 'A', (4, 3): 'A', (5, 4): 'A'} : {(9, 2): 'A', (8, 3): 'A', (7, 4): 'A'};
  return s.edit({...clear, ...tilt});
}

/// Slides the eye's iris one pixel left or right.
Sprite _lookEye(Sprite s, int look) {
  if (look == 0) return s;
  final rows = [...s.rows];
  for (final y in [2, 3, 4]) {
    final r = rows[y];
    final inner = r.substring(2, r.length - 2);
    final shifted = look < 0 ? '${inner.substring(1)}W' : 'W${inner.substring(0, inner.length - 1)}';
    rows[y] = r.substring(0, 2) + shifted + r.substring(r.length - 2);
  }
  return Sprite(rows);
}

const _eyeShut = Sprite([
  '...........',
  '...........',
  '...........',
  'TTTTTTTTTTT',
  '.T.T.T.T.T.',
  '...........',
  '...........',
]);
