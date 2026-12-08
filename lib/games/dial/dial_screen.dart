import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../services/fx.dart';
import '../../theme/palette.dart';
import '../../widgets/pixel_ui.dart';
import '../../widgets/secret_pass.dart';
import '../../widgets/sprites.dart';
import '../common.dart';
import '../how_to_play.dart';
import 'dial.dart';
import '../../l10n/l10n.dart';

enum _Phase { setup, clue, guess, reveal }

class DialScreen extends StatefulWidget {
  const DialScreen({super.key});

  @override
  State<DialScreen> createState() => _DialScreenState();
}

class _DialScreenState extends State<DialScreen> {
  final _spectrums = ShuffledQueue(spectrums);
  late DialRound _round = DialRound(spectrum: _spectrums.next());
  _Phase _phase = _Phase.setup;

  /// Custom mode: the clue giver writes both ends and places the target.
  bool _custom = false;
  final _leftCtrl = TextEditingController();
  final _rightCtrl = TextEditingController();
  double _customTarget = 50;

  double _guess = 50;
  int _turn = 0;
  int _total = 0;
  int _rounds = 0;

  List<String> get _players => context.app.players;
  String? get _giver => _players.isEmpty ? null : _players[_turn % _players.length];

  @override
  void dispose() {
    _leftCtrl.dispose();
    _rightCtrl.dispose();
    super.dispose();
  }

  void _start(bool custom) {
    Fx.start();
    setState(() {
      _custom = custom;
      _newRound();
    });
  }

  void _newRound() {
    _round = DialRound(spectrum: _spectrums.next());
    _leftCtrl.clear();
    _rightCtrl.clear();
    _customTarget = DialRound.randomTarget().toDouble();
    _guess = 50;
    _phase = _Phase.clue;
  }

  void _next() => setState(() {
    _turn++;
    _newRound();
  });

  Spectrum get _customSpectrum {
    String end(TextEditingController c, String fallback) => c.text.trim().isEmpty ? fallback : c.text.trim();
    return Spectrum(end(_leftCtrl, tr(context, 'Left')), end(_rightCtrl, tr(context, 'Right')));
  }

  void _hide() {
    Fx.close();
    FocusScope.of(context).unfocus();
    setState(() {
      if (_custom) _round = DialRound.custom(spectrum: _customSpectrum, target: _customTarget.round());
      _phase = _Phase.guess;
    });
  }

  void _lockIn() {
    final pts = _round.score(_guess);
    pts == 0 ? Fx.lose() : (pts == 4 ? Fx.win() : Fx.correct());
    setState(() {
      _total += pts;
      _rounds++;
      _phase = _Phase.reveal;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PixelScaffold(
      title: 'Dial It In',
      onHelp: () => showHowToPlay(context, 'dial'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: switch (_phase) {
          _Phase.setup => _setup(context),
          _Phase.clue => SecretPass(
            key: ValueKey('dial-$_turn'),
            to: _giver ?? 'the clue giver',
            icon: Sprites.dial,
            hint: 'Only the clue giver looks. Everyone else, eyes off!',
            secret: _custom ? _customClue : _clue,
          ),
          _Phase.guess => _guessView(context),
          _Phase.reveal => _reveal(context),
        },
      ),
    );
  }

  Widget _setup(BuildContext context) {
    final pal = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        PixelDial(spectrum: const Spectrum('Cold', 'Hot'), target: 68, guess: 61),
        const SizedBox(height: 20),
        Text(
          tr(context, 'One person sees where the target is and gives a clue. Everyone else turns the dial to find it.'),
          textAlign: TextAlign.center,
          style: PixelFonts.body(pal.text),
        ),
        const Spacer(),
        PixelButton(label: 'Use the scale deck', expand: true, onTap: () => _start(false)),
        const SizedBox(height: 10),
        PixelButton(
          label: 'Make your own dial',
          expand: true,
          color: pal.secondary,
          onTap: () => _start(true),
        ),
        const SizedBox(height: 8),
        Text(
          tr(context, 'Make your own: the clue giver names both ends and sets the target. No prompts.'),
          textAlign: TextAlign.center,
          style: PixelFonts.body(pal.textDim, size: 20),
        ),
      ],
    );
  }

  Widget _clue(BuildContext context) {
    final pal = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr(context, 'THE TARGET IS HERE'), style: PixelFonts.title(pal.primary, size: 11)),
        const SizedBox(height: 16),
        PixelDial(spectrum: _round.spectrum, target: _round.target),
        const SizedBox(height: 20),
        Text(
          tr(context, 'Think of one thing that sits at the target between "{left}" and "{right}". Say it out loud.', {
            'left': tr(context, _round.spectrum.left),
            'right': tr(context, _round.spectrum.right),
          }),
          style: PixelFonts.body(pal.text),
        ),
        const Spacer(),
        PixelButton(
          label: 'New scale',
          expand: true,
          size: 11,
          color: pal.panel,
          textColor: pal.text,
          onTap: () => setState(() => _round = DialRound(spectrum: _spectrums.next())),
        ),
        const SizedBox(height: 10),
        PixelButton(label: 'Hide it, team guesses', expand: true, onTap: _hide),
      ],
    );
  }

  Widget _endField(TextEditingController ctrl, String hint, Key key) {
    final pal = context.pal;
    return PixelBox(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      shadow: false,
      child: TextField(
        key: key,
        controller: ctrl,
        textCapitalization: TextCapitalization.sentences,
        maxLength: 18,
        style: PixelFonts.body(pal.text, size: 24),
        cursorColor: pal.accent,
        decoration: InputDecoration(
          border: InputBorder.none,
          counterText: '',
          hintText: hint,
          hintStyle: PixelFonts.body(pal.textDim, size: 24),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _customClue(BuildContext context) {
    final pal = context.pal;
    return ListView(
      children: [
        Text(tr(context, 'MAKE YOUR DIAL'), style: PixelFonts.title(pal.primary, size: 11)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _endField(_leftCtrl, 'Left end', const Key('dial-left'))),
            const SizedBox(width: 10),
            Expanded(child: _endField(_rightCtrl, 'Right end', const Key('dial-right'))),
          ],
        ),
        const SizedBox(height: 16),
        PixelDial(
          spectrum: _customSpectrum,
          target: _customTarget.round(),
          onChanged: (v) => setState(() => _customTarget = v),
        ),
        const SizedBox(height: 12),
        Text(
          tr(context, 'Drag the dial to put the target where you want it, then give a clue out loud.'),
          style: PixelFonts.body(pal.text),
        ),
        const SizedBox(height: 16),
        PixelButton(label: 'Hide it, team guesses', expand: true, onTap: _hide),
      ],
    );
  }

  Widget _guessView(BuildContext context) {
    final pal = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr(context, '{name} GAVE A CLUE', {'name': (_giver ?? tr(context, 'the clue giver')).toUpperCase()}),
          style: PixelFonts.title(pal.textDim, size: 11),
        ),
        const SizedBox(height: 16),
        PixelDial(spectrum: _round.spectrum, guess: _guess, onChanged: (v) => setState(() => _guess = v)),
        const SizedBox(height: 20),
        Text(tr(context, 'Talk it over, then turn the dial to where the clue belongs.'), style: PixelFonts.body(pal.text)),
        const Spacer(),
        PixelButton(label: 'Lock it in', expand: true, onTap: _lockIn),
      ],
    );
  }

  Widget _reveal(BuildContext context) {
    final pal = context.pal;
    final pts = _round.score(_guess);
    final giver = _giver ?? tr(context, 'The clue giver');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelDial(spectrum: _round.spectrum, target: _round.target, guess: _guess),
        const Spacer(),
        Text(
          tr(context, switch (pts) {
            4 => 'BULLSEYE!',
            0 => 'MISSED!',
            _ => 'CLOSE!',
          }),
          textAlign: TextAlign.center,
          style: PixelFonts.title(pts == 0 ? pal.primary : pal.secondary, size: 22),
        ),
        const SizedBox(height: 8),
        Text('+$pts', textAlign: TextAlign.center, style: PixelFonts.title(pal.accent, size: 18)),
        const SizedBox(height: 10),
        Text(
          switch (pts) {
            4 => tr(context, '{name} hands out a penalty.', {'name': giver}),
            0 => tr(context, 'The guessers take a penalty.'),
            _ => tr(context, 'Nobody takes a penalty this time.'),
          },
          textAlign: TextAlign.center,
          style: PixelFonts.body(pal.text),
        ),
        const SizedBox(height: 6),
        Text(
          tr(context, _rounds == 1 ? 'Team score: {score} in {n} round' : 'Team score: {score} in {n} rounds', {
            'score': _total,
            'n': _rounds,
          }),
          textAlign: TextAlign.center,
          style: PixelFonts.body(pal.textDim),
        ),
        const Spacer(),
        PixelButton(label: 'Next clue giver', expand: true, onTap: _next),
      ],
    );
  }
}

/// A half-moon dial, drawn in chunky pixels. 0 is the far left, 100 the far
/// right. Shows the scoring wedges around [target] when given, and a needle
/// at [guess]; drag or tap to turn it when [onChanged] is set.
class PixelDial extends StatelessWidget {
  const PixelDial({super.key, required this.spectrum, this.target, this.guess, this.onChanged});

  final Spectrum spectrum;
  final int? target;
  final double? guess;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            // Pivot sits on the bottom edge, in the middle.
            final size = Size(w, w / 2 + w * 0.04);
            final pivot = Offset(w / 2, w / 2);
            // The value the needle (or target, while setting it) sits at now.
            var current = guess ?? target?.toDouble();
            void turn(Offset p) {
              final d = p - pivot;
              // Below the pivot counts as the nearest end.
              final angle = d.dy > 0 ? (d.dx < 0 ? pi : 0.0) : atan2(-d.dy, d.dx);
              final v = ((1 - angle / pi) * 100).clamp(0, 100).toDouble();
              // A click and a haptic tick every few steps, like a real dial.
              if (current == null || (v / 4).floor() != (current! / 4).floor()) Fx.detent();
              current = v;
              onChanged?.call(v);
            }

            final dial = CustomPaint(size: size, painter: _DialPainter(pal, target, guess));
            if (onChanged == null) return KeyedSubtree(key: const Key('dial-bar'), child: dial);
            // Claim the finger straight away so a page scroll never steals the drag.
            return Listener(
              key: const Key('dial-bar'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => turn(e.localPosition),
              onPointerMove: (e) => turn(e.localPosition),
              onPointerUp: (_) => Fx.play(Sfx.select),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: {
                  EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                    EagerGestureRecognizer.new,
                    (_) {},
                  ),
                },
                child: dial,
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text('< ${tr(context, spectrum.left)}', style: PixelFonts.title(pal.text, size: 10))),
            Expanded(
              child: Text(
                '${tr(context, spectrum.right)} >',
                textAlign: TextAlign.right,
                style: PixelFonts.title(pal.text, size: 10),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.pal, this.target, this.guess);
  final SipPalette pal;
  final int? target;
  final double? guess;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    // About 30 chunky pixels from the pivot to the rim.
    final px = max(4.0, (r / 30).floorToDouble());
    final rim = px * 2;
    final hub = px * 3;
    final bands = [pal.accent, pal.secondary, pal.primary];
    final needleAngle = guess == null ? null : pi * (1 - guess! / 100);
    final dir = needleAngle == null ? null : Offset(cos(needleAngle), sin(needleAngle));
    final paint = Paint()..isAntiAlias = false;

    final cols = (size.width / px).ceil();
    final rows = (r / px).ceil() + 1;
    for (var j = 0; j < rows; j++) {
      for (var i = 0; i < cols; i++) {
        // Cell centre relative to the pivot, y pointing up.
        final dx = (i + 0.5) * px - r;
        final dy = r - (j + 0.5) * px;
        final dist = sqrt(dx * dx + dy * dy);
        if (dist > r || dy < -px) continue;
        final v = (1 - atan2(max(dy, 0), dx) / pi) * 100;

        Color c;
        if (dist > r - rim) {
          c = pal.border;
        } else if (dist <= hub) {
          c = dist <= hub - px ? pal.text : pal.cardBlack;
        } else if (dir != null && _onNeedle(dx, dy, dir, px, r - rim - px)) {
          c = pal.text;
        } else {
          c = pal.cardBlack;
          if (target != null) {
            final off = (v - target!).abs();
            for (var b = DialRound.bands.length - 1; b >= 0; b--) {
              if (off <= DialRound.bands[b]) c = bands[2 - b];
            }
          }
          // Tick marks every tenth, just inside the rim.
          if (dist > r - rim - px * 1.5 && _nearTick(v, dist, px)) c = pal.textDim;
        }
        paint.color = c;
        canvas.drawRect(Rect.fromLTWH(i * px, j * px, px + 0.5, px + 0.5), paint);
      }
    }

    // Points in each wedge, like the real game.
    if (target != null) {
      for (final (b, pts) in [(0, 4), (1, 3), (2, 2)]) {
        final inner = b == 0 ? 0 : DialRound.bands[b - 1];
        final mid = (inner + DialRound.bands[b]) / 2;
        for (final side in b == 0 ? const [0] : const [-1, 1]) {
          final v = target! + side * mid;
          if (v < 2 || v > 98) continue;
          final a = pi * (1 - v / 100);
          final at = Offset(r + cos(a) * r * 0.72, r - sin(a) * r * 0.72);
          final tp = TextPainter(
            text: TextSpan(text: '$pts', style: PixelFonts.title(pal.cardBlack, size: max(8, px * 2))),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
        }
      }
    }
  }

  bool _onNeedle(double dx, double dy, Offset dir, double px, double length) {
    final along = dx * dir.dx + dy * dir.dy;
    if (along < 0 || along > length) return false;
    final across = (dx * dir.dy - dy * dir.dx).abs();
    return across <= px * 0.75;
  }

  bool _nearTick(double v, double dist, double px) {
    final nearest = (v / 10).round() * 10;
    // Arc distance from the tick, in pixels at this radius.
    return (v - nearest).abs() / 100 * pi * dist < px * 0.6;
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.pal != pal || old.target != target || old.guess != guess;
}
