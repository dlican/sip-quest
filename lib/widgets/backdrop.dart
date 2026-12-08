import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/palette.dart';

/// A living pixel-art scene for each style, painted behind every screen:
/// snow falling on Frost Byte's peaks, embers rising from Lava Forge's
/// volcano, and so on. Scenes sit mostly along the bottom and stay dim so
/// text on top is always easy to read.
class StyleBackdrop extends StatefulWidget {
  const StyleBackdrop({super.key, required this.palette});
  final SipPalette palette;

  /// Widget tests switch motion off so pumpAndSettle can finish.
  static bool animate = true;

  /// One clock for every screen, so the snow doesn't restart on navigation.
  static final Stopwatch _clock = Stopwatch()..start();

  @override
  State<StyleBackdrop> createState() => _StyleBackdropState();
}

class _StyleBackdropState extends State<StyleBackdrop> with SingleTickerProviderStateMixin {
  // Pixel art moves in steps, so ~12 frames a second is plenty and easy on
  // the battery.
  static const _frameMs = 83;
  final _frame = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker((_) {
    final f = StyleBackdrop._clock.elapsedMilliseconds ~/ _frameMs;
    if (f != _frame.value) _frame.value = f;
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "reduce motion" setting.
    final still = !StyleBackdrop.animate || MediaQuery.disableAnimationsOf(context);
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) _ticker.start();
    _frame.value = still ? 0 : StyleBackdrop._clock.elapsedMilliseconds ~/ _frameMs;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _BackdropPainter(widget.palette, _frame), size: Size.infinite),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.pal, this.frame) : super(repaint: frame);
  final SipPalette pal;
  final ValueNotifier<int> frame;

  /// Seconds on the shared clock, in whole animation frames.
  double get t => frame.value * 0.083;

  /// Size of one scene pixel, in logical pixels.
  static const double px = 6;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Grid(canvas, size, px);
    switch (pal.id) {
      case 'neon':
        _synthwave(g);
      case 'tavern':
        _tavern(g);
      case 'pocket':
        _hills(g);
      case 'amber':
        _terminal(g);
      case 'ocean':
        _ocean(g);
      case 'sunset':
        _sunset(g);
      case 'lava':
        _volcano(g);
      case 'frost':
        _mountains(g);
    }
  }

  Color _a(Color c, double alpha) => c.withValues(alpha: alpha);

  /// Scattered single-pixel stars across the top part of the screen.
  void _stars(_Grid g, Color c, {int count = 40, double top = 0.6, int seed = 1}) {
    final r = Random(seed);
    for (var i = 0; i < count; i++) {
      final x = r.nextInt(g.cols), y = r.nextInt((g.rows * top).round());
      // Each star twinkles on its own rhythm.
      final glow = sin(t * (0.8 + r.nextDouble() * 1.6) + r.nextDouble() * 6);
      if (glow > -0.4) g.cell(x, y, glow > 0.7 ? c.withValues(alpha: min(1, c.a * 2)) : c);
    }
  }

  /// Particles that drift through a band of rows and wrap around: snow
  /// falls ([speed] > 0), bubbles and embers rise ([speed] < 0). [speed] is in
  /// scene pixels per second; [wobble] sways them side to side.
  void _drift(
    _Grid g, {
    required int seed,
    required int count,
    required double speed,
    required Color color,
    double wobble = 1,
    double top = 0,
    double bottom = 1,
    bool flicker = false,
    bool big = false,
  }) {
    final r = Random(seed);
    final y0 = g.rows * top, span = g.rows * (bottom - top);
    for (var i = 0; i < count; i++) {
      final x = r.nextDouble() * g.cols, phase = r.nextDouble() * span;
      final v = speed * (0.6 + r.nextDouble() * 0.8);
      final sway = r.nextDouble() * 6;
      final y = y0 + (phase + v * t) % span;
      final cx = (x + sin(t * 1.3 + sway) * wobble).round();
      if (flicker && sin(t * 9 + sway * 3) < -0.6) continue;
      final c = flicker && sin(t * 5 + sway) > 0.5 ? color.withValues(alpha: min(1, color.a * 1.8)) : color;
      g.cell(cx, y.floor(), c);
      if (big && i % 3 == 0) {
        g.cell(cx - 1, y.floor() + 1, c);
        g.cell(cx + 1, y.floor() + 1, c);
        g.cell(cx, y.floor() + 2, c);
      }
    }
  }

  // Neon Arcade: striped sun sinking into a perspective grid.
  void _synthwave(_Grid g) {
    _stars(g, _a(pal.text, 0.25));
    final horizon = (g.rows * 0.8).round();
    final cx = g.cols / 2;
    final rad = g.cols * 0.24;
    for (var y = (horizon - rad).floor(); y < horizon; y++) {
      // Stripes get thicker towards the horizon.
      final fromTop = y - (horizon - rad);
      final gap = fromTop > rad * 0.45 && (y % 3 == 0 || (fromTop > rad * 0.75 && y % 3 == 1));
      if (gap) continue;
      final t = fromTop / rad;
      final color = Color.lerp(pal.accent, pal.primary, t)!;
      for (var x = 0; x < g.cols; x++) {
        if (pow(x + 0.5 - cx, 2) + pow(y + 0.5 - horizon, 2) <= rad * rad) g.cell(x, y, _a(color, 0.35));
      }
    }
    final line = _a(pal.secondary, 0.35);
    g.rect(0, horizon, g.cols, horizon + 1, line);
    // Floor: horizontal lines bunching towards the horizon and rolling
    // towards you, rays fanning out.
    final roll = (t * 0.7) % 1.0;
    for (var i = 0; horizon + (i + roll) * (i + roll) / 2 < g.rows; i++) {
      final y = horizon + ((i + roll) * (i + roll) / 2).round();
      if (y > horizon) g.rect(0, y, g.cols, y + 1, _a(pal.secondary, 0.22));
    }
    for (var k = -6; k <= 6; k++) {
      for (var y = horizon; y < g.rows; y++) {
        final x = (cx + k * (y - horizon) * 0.9).floor();
        g.cell(x, y, _a(pal.secondary, 0.22));
      }
    }
  }

  // Pixel Tavern: stone wall, hanging banners and a plank floor.
  void _tavern(_Grid g) {
    final mortar = _a(pal.border, 0.08);
    for (var y = 0; y < g.rows * 0.82; y += 4) {
      g.rect(0, y, g.cols, y + 1, mortar);
      final shift = (y ~/ 4).isEven ? 0 : 4;
      for (var x = shift; x < g.cols; x += 8) {
        g.rect(x, y, x + 1, y + 4, mortar);
      }
    }
    // Banners.
    for (final (x, c) in [(g.cols ~/ 6, pal.accent), (g.cols * 5 ~/ 6 - 4, pal.secondary)]) {
      final top = (g.rows * 0.12).round();
      g.rect(x - 1, top, x + 6, top + 1, _a(pal.border, 0.3));
      g.rect(x, top + 1, x + 5, top + 14, _a(c, 0.25));
      g.rect(x + 2, top + 4, x + 3, top + 8, _a(pal.border, 0.3));
      for (var i = 0; i < 3; i++) {
        g.cell(x + i * 2, top + 14, _a(c, 0.25));
      }
    }
    // Torches flicker between the banners.
    for (final x in [g.cols * 38 ~/ 100, g.cols * 62 ~/ 100]) {
      final y = (g.rows * 0.2).round();
      g.rect(x, y, x + 2, y + 5, _a(pal.border, 0.3));
      g.rect(x - 1, y, x + 3, y + 1, _a(pal.border, 0.3));
      final f = (t * 8).floor() + x;
      final flame = _a(pal.accent, 0.5), core = _a(pal.primary, 0.55);
      g.rect(x, y - 2, x + 2, y, flame);
      g.cell(x + (f % 2), y - 3, flame);
      if (f % 3 != 0) g.cell(x + 1 - (f % 2), y - 4, _a(pal.accent, 0.35));
      g.cell(x + (f % 2), y - 1, core);
    }
    _drift(g, seed: 5, count: 18, speed: 0.6, color: _a(pal.text, 0.14), wobble: 2, bottom: 0.82);

    // Floor planks.
    final floor = (g.rows * 0.82).round();
    g.rect(0, floor, g.cols, g.rows, _a(pal.panel, 0.55));
    for (var y = floor; y < g.rows; y += 3) {
      g.rect(0, y, g.cols, y + 1, _a(pal.bg, 0.6));
      final off = ((y - floor) ~/ 3) * 7 % 13;
      for (var x = off; x < g.cols; x += 13) {
        g.cell(x, y + 1, _a(pal.bg, 0.6));
        g.cell(x, y + 2, _a(pal.bg, 0.6));
      }
    }
  }

  // Pocket Mono: puffy clouds over rolling hills.
  void _hills(_Grid g) {
    final cloud = _a(pal.panel, 0.6);
    for (final (cx, cy, w) in [(0.2, 0.1, 9), (0.75, 0.2, 12), (0.4, 0.34, 7)]) {
      // Clouds drift right and wrap around, the small ones a bit slower.
      final lap = g.cols + w + 4;
      final x = ((g.cols * cx + t * w * 0.12) % lap).round() - w - 2, y = (g.rows * cy).round();
      g.rect(x, y, x + w, y + 2, cloud);
      g.rect(x + 2, y - 2, x + w - 3, y, cloud);
      g.rect(x + 3, y - 3, x + 5, y - 2, cloud);
    }
    for (final (base, amp, period, phase, c) in [
      (0.78, 5.0, 26.0, 0.0, _a(pal.panel, 0.55)),
      (0.86, 4.0, 18.0, 2.0, _a(pal.bgAlt, 1.0)),
    ]) {
      for (var x = 0; x < g.cols; x++) {
        final top = (g.rows * base - (sin(x / period * 2 * pi + phase) + 1) / 2 * amp).round();
        g.rect(x, top, x + 1, g.rows, c);
      }
    }
  }

  // Amber Terminal: faint lines of code and a block cursor.
  void _terminal(_Grid g) {
    final ink = _a(pal.textDim, 0.14);
    // Output scrolls up a line at a time; each line is the same every pass.
    const pitch = 3;
    final scroll = (t * 1.2).floor();
    final lines = g.rows ~/ pitch;
    for (var k = 0; k < lines; k++) {
      final n = k + scroll;
      final r = Random(n * 7919);
      if (r.nextInt(6) == 0) continue;
      final y = 2 + k * pitch;
      if (y > g.rows - 7) break;
      var x = 2 + r.nextInt(2) * 3;
      final words = 1 + r.nextInt(5);
      for (var w = 0; w < words && x < g.cols - 4; w++) {
        final len = 2 + r.nextInt(7);
        g.rect(x, y, min(x + len, g.cols - 2), y + 1, ink);
        x += len + 2;
      }
    }
    // Prompt with a blinking cursor.
    g.rect(2, g.rows - 5, 3, g.rows - 4, _a(pal.primary, 0.3));
    if ((t * 2).floor().isEven) g.rect(5, g.rows - 6, 7, g.rows - 3, _a(pal.primary, 0.35));
  }

  // Deep Sea: bubbles drifting up from seaweed and a sandy floor.
  void _ocean(_Grid g) {
    final r = Random(9);
    _drift(g, seed: 9, count: 26, speed: -2.2, color: _a(pal.text, 0.3), wobble: 1.2, bottom: 0.9, big: true);
    final sand = (g.rows * 0.9).round();
    for (var x = 0; x < g.cols; x++) {
      final bump = (sin(x / 7) * 1.2).round();
      g.rect(x, sand + bump, x + 1, g.rows, _a(pal.accent, 0.28));
    }
    for (var i = 0; i < 7; i++) {
      final x = (g.cols * (i + 0.5) / 7 + r.nextInt(5) - 2).round();
      final h = 10 + r.nextInt(14);
      for (var k = 0; k < h; k++) {
        // The tips sway more than the roots.
        final sway = (sin(k / 2.5 + i + t * 1.4) * (0.4 + k / h * 1.4)).round();
        g.rect(x + sway, sand - k, x + sway + 2, sand - k + 1, _a(pal.secondary, 0.42));
      }
    }
  }

  // Vapor Sunset: a huge sun, a glowing horizon and palm trees.
  void _sunset(_Grid g) {
    _stars(g, _a(pal.text, 0.2), count: 25, top: 0.4);
    final horizon = (g.rows * 0.78).round();
    final cx = g.cols * 0.5;
    final rad = g.cols * 0.3;
    for (var y = (horizon - rad).floor(); y < horizon; y++) {
      final t = (y - (horizon - rad)) / rad;
      if (t > 0.5 && y % 4 == 0) continue;
      final c = Color.lerp(pal.accent, pal.primary, t)!;
      for (var x = 0; x < g.cols; x++) {
        if (pow(x + 0.5 - cx, 2) + pow(y + 0.5 - horizon, 2) <= rad * rad) g.cell(x, y, _a(c, 0.3));
      }
    }
    g.rect(0, horizon, g.cols, g.rows, _a(pal.secondary, 0.12));
    // The sea shimmers: stripes slide towards you, broken into glints.
    final drift = (t * 1.5).floor() % 3;
    for (var y = horizon + 1 + drift; y < g.rows; y += 3) {
      for (var x = 0; x < g.cols; x += 6) {
        final len = 3 + ((x + y + (t * 2).floor()) % 3);
        g.rect(x, y, x + len, y + 1, _a(pal.border, 0.16));
      }
    }
    // Palms stand in front of the sun so their silhouettes show.
    for (final (x, h, lean) in [(g.cols * 27 ~/ 100, 24, 1), (g.cols * 72 ~/ 100, 19, -1)]) {
      _palm(g, x, horizon, h, lean, pal.cardBlack);
    }
  }

  void _palm(_Grid g, int x, int ground, int h, int lean, Color c) {
    for (var k = 0; k < h; k++) {
      final dx = (lean * k * k / (h * 3)).round();
      g.rect(x + dx, ground - k, x + dx + 2, ground - k + 1, c);
    }
    final top = (x + lean * h / 3).round();
    final y = ground - h;
    for (final (dx, dy) in [(-1, 0), (1, 0), (-1, 1), (1, 1)]) {
      for (var i = 0; i < 7; i++) {
        g.cell(top + 1 + dx * i, y + dy * (i * i ~/ 7) + (dy == 0 ? i ~/ 3 : 0), c);
      }
    }
  }

  // Lava Forge: a volcano with lava running down and embers in the air.
  void _volcano(_Grid g) {
    final r = Random(13);
    _drift(g, seed: 13, count: 18, speed: -3, color: _a(pal.accent, 0.35), wobble: 1.5, bottom: 0.7, flicker: true);
    _drift(g, seed: 14, count: 14, speed: -2, color: _a(pal.primary, 0.35), wobble: 2, bottom: 0.7, flicker: true);
    final base = g.rows;
    final peak = (g.rows * 0.66).round();
    final cx = g.cols / 2;
    final crater = 5;
    for (var x = 0; x < g.cols; x++) {
      final d = (x + 0.5 - cx).abs();
      final top = d < crater ? peak + 1 : peak + ((d - crater) * 0.9).round();
      if (top < base) g.rect(x, top, x + 1, base, _a(pal.panel, 0.9));
    }
    // Glow in the crater and lava streams.
    g.rect((cx - crater).round(), peak, (cx + crater).round(), peak + 1, _a(pal.primary, 0.6));
    for (final dir in [-1, 1]) {
      var x = cx + dir * 2;
      for (var y = peak + 1; y < base; y++) {
        x += dir * (0.5 + 0.4 * sin(y / 3));
        // Bright blobs flow down the stream.
        final hot = (y - (t * 5).floor()) % 7 < 2;
        g.cell(x.round(), y, _a(hot ? pal.accent : pal.primary, hot ? 0.6 : 0.45));
      }
    }
    // Sparks spit from the crater, changing every few frames.
    final spit = Random(r.nextInt(99) + (t * 4).floor());
    for (var i = 0; i < 6; i++) {
      g.cell((cx + spit.nextInt(9) - 4).round(), peak - 2 - spit.nextInt(6), _a(pal.accent, 0.5));
    }
  }

  // Frost Byte: snowfall over snow-capped mountains.
  void _mountains(_Grid g) {
    _drift(g, seed: 21, count: 45, speed: 2.5, color: _a(pal.text, 0.22), wobble: 1.5);
    void range(List<(double, double)> peaks, double base, Color rock, Color snow) {
      for (var x = 0; x < g.cols; x++) {
        // Height is the tallest of the triangular peaks over this column.
        var top = g.rows * base;
        var cap = 0.0;
        for (final (px, ph) in peaks) {
          final peakX = g.cols * px, peakY = g.rows * ph;
          final y = peakY + (x + 0.5 - peakX).abs() * 0.85;
          if (y < top) {
            top = y;
            cap = peakY + 4 + (x % 3 == 0 ? 1 : 0);
          }
        }
        final t = top.round();
        g.rect(x, t, x + 1, g.rows, rock);
        if (cap > t) g.rect(x, t, x + 1, cap.round(), snow);
      }
    }

    range([(0.15, 0.62), (0.5, 0.56), (0.85, 0.6)], 0.8, _a(pal.panel, 0.55), _a(pal.text, 0.28));
    range([(0.32, 0.7), (0.7, 0.68)], 0.86, _a(pal.panel, 0.95), _a(pal.text, 0.45));
    g.rect(0, (g.rows * 0.9).round(), g.cols, g.rows, _a(pal.text, 0.18));
    // A few closer, faster flakes fall in front of the peaks.
    _drift(g, seed: 22, count: 15, speed: 4, color: _a(pal.text, 0.3), wobble: 2, big: true);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.pal != pal || old.frame != frame;
}

/// Paints whole scene pixels on a [px]-sized grid.
class _Grid {
  _Grid(this.canvas, Size size, this.px)
    : cols = (size.width / px).ceil(),
      rows = (size.height / px).ceil();
  final Canvas canvas;
  final double px;
  final int cols;
  final int rows;
  final _paint = Paint()..isAntiAlias = false;

  void cell(int x, int y, Color c) => rect(x, y, x + 1, y + 1, c);

  void rect(int x0, int y0, int x1, int y1, Color c) {
    if (x1 <= x0 || y1 <= y0) return;
    _paint.color = c;
    canvas.drawRect(Rect.fromLTRB(x0 * px, y0 * px, x1 * px, y1 * px), _paint);
  }
}
