import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../games/how_to_play.dart';
import '../games/registry.dart';
import '../theme/palette.dart';
import '../widgets/game_icon.dart';
import '../widgets/motion.dart';
import '../widgets/pixel_ui.dart';
import '../widgets/sprites.dart';
import 'about_screen.dart';
import 'feedback_screen.dart';
import 'players_screen.dart';
import 'settings_screen.dart';
import '../l10n/l10n.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // Tiles slide in one after another when the app opens.
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  // Drives every tile's idle icon animation.
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _idle.dispose();
    super.dispose();
  }

  void _open(GameMode g) => Navigator.of(context).push(MaterialPageRoute(builder: g.builder));

  Widget _stagger(int i, Widget child) {
    final start = (i * 0.05).clamp(0.0, 0.6);
    final anim = CurvedAnimation(parent: _intro, curve: Interval(start, start + 0.4, curve: Motion.enter));
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pal = app.palette;
    final safe = MediaQuery.paddingOf(context);
    return PixelScaffold(
      title: '',
      showBack: false,
      fullBleed: true,
      // Not lazy: the list is short and every tile stays findable in tests.
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16 + safe.left, safe.top + 12, 16 + safe.right, safe.bottom + 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(
            alignment: Alignment.centerRight,
            child: PixelIconButton(
              icon: Icons.settings,
              tooltip: 'Settings',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ),
          const Center(child: _BouncingDie()),
          const SizedBox(height: 14),
          Center(
            child: Text('PARTY PARTY',
                style: PixelFonts.title(pal.primary, size: 28).copyWith(
                  shadows: [Shadow(color: pal.secondary, offset: const Offset(3, 3))],
                )),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(tr(context, 'one phone, the whole party'),
                style: PixelFonts.body(pal.textDim, size: 24)),
          ),
          const SizedBox(height: 20),
          // Same height for both, even when one label wraps to two lines.
          IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: PixelButton(
                  label: app.players.isEmpty
                      ? 'Names (optional)'
                      : tr(context, 'Names: {count}', {'count': app.players.length}),
                  size: 10,
                  expand: true,
                  color: pal.secondary,
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const PlayersScreen())),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PixelButton(
                  label: tr(context, 'Style: {style}', {'style': tr(context, pal.name)}),
                  size: 10,
                  expand: true,
                  color: pal.accent,
                  onTap: app.cyclePalette,
                ),
              ),
            ],
          ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < gameModes.length; i++) ...[
            _stagger(
              i,
              _GameTile(
                game: gameModes[i],
                clock: _idle,
                phase: i * 0.37 % 1.0,
                onTap: () => _open(gameModes[i]),
                onHelp: () => showHowToPlay(context, gameModes[i].id),
              ),
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 12),
          Center(
            child: Text(tr(context, 'Your table picks the penalty: a dare, a push-up, a silly hat.'),
                textAlign: TextAlign.center,
                style: PixelFonts.body(pal.textDim, size: 20)),
          ),
          const SizedBox(height: 16),
          PixelButton(
            label: 'About the developer',
            size: 10,
            expand: true,
            color: pal.panel,
            textColor: pal.text,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
          ),
          const SizedBox(height: 10),
          PixelButton(
            label: 'Send feedback',
            size: 10,
            expand: true,
            color: pal.panel,
            textColor: pal.text,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FeedbackScreen())),
          ),
        ]),
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({
    required this.game,
    required this.clock,
    required this.phase,
    required this.onTap,
    required this.onHelp,
  });
  final GameMode game;
  final Animation<double> clock;
  final double phase;
  final VoidCallback onTap;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Pressable(
      onTap: onTap,
      child: PixelBox(
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              color: pal.bg,
              alignment: Alignment.center,
              // Smaller pixels leave room for the idle motion inside the box.
              child: AnimatedGameIcon(id: game.id, sprite: game.icon, clock: clock, phase: phase, pixel: 4),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr(context, game.title).toUpperCase(),
                      style: PixelFonts.title(pal.accent, size: 13)),
                  const SizedBox(height: 6),
                  Text(tr(context, game.tagline), style: PixelFonts.body(pal.text, size: 22)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: tr(context, 'How to play {game}', {'game': tr(context, game.title)}),
              child: Pressable(
                key: Key('help-${game.id}'),
                onTap: onHelp,
                sound: false,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: pal.bg,
                    border: Border.all(color: pal.secondary, width: 3),
                  ),
                  child: Text('?', style: PixelFonts.title(pal.secondary, size: 14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title die: bobs and tips like it is about to be rolled, with
/// sparkles drifting up. Motion snaps to the sprite's pixel grid so it
/// stays crisp and retro.
class _BouncingDie extends StatefulWidget {
  const _BouncingDie();

  @override
  State<_BouncingDie> createState() => _BouncingDieState();
}

class _BouncingDieState extends State<_BouncingDie>
    with SingleTickerProviderStateMixin {
  static const double _px = 7;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _snap(double v, double step) => (v / step).roundToDouble() * step;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    const die = Sprites.die;
    final w = die.width * _px;
    final h = die.height * _px;
    const headroom = 5 * _px;
    return SizedBox(
      width: w + 2 * _px,
      height: h + headroom + _px,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 2 * math.pi;
          final bob = _snap(math.sin(t) * 1.5 * _px, _px / 2);
          final tilt = _snap(math.sin(t + math.pi / 2) * 0.09, 0.03);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Sparkles rise from the die at staggered phases.
              for (var i = 0; i < 3; i++) _bubble(pal.text, i, bob, headroom),
              Positioned(
                left: _px,
                top: headroom + bob,
                child: Transform.rotate(
                  angle: tilt,
                  alignment: Alignment.bottomCenter,
                  child: PixelSprite(die, pixel: _px),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bubble(Color color, int i, double bob, double headroom) {
    final phase = (_c.value + i / 3) % 1.0;
    final rise = _snap(phase * (headroom + 2 * _px), _px / 2);
    final size = i == 1 ? _px : _px * 0.7;
    final x =
        _px * (2.5 + i * 2.2) +
        _snap(math.sin(phase * 2 * math.pi) * _px * 0.5, _px / 2);
    return Positioned(
      left: x,
      top: headroom + 2 * _px + bob - rise,
      child: Opacity(
        opacity: phase < 0.6 ? 1.0 : ((1 - phase) / 0.4).clamp(0.0, 1.0),
        child: Container(width: size, height: size, color: color),
      ),
    );
  }
}
