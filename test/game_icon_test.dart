import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sip_quest/app_state.dart';
import 'package:sip_quest/games/registry.dart';
import 'package:sip_quest/widgets/game_icon.dart';
import 'package:sip_quest/widgets/sprites.dart';

void main() {
  // Matches the home tile: a 72px box with the icon drawn at 4px per pixel.
  const box = 72.0;
  const margin = 4.0;

  for (final g in gameModes) {
    testWidgets('${g.title} icon stays clear of its box edges', (tester) async {
      final clock = ValueNotifier(0.0);
      final anim = _Driven(clock);
      await tester.pumpWidget(
        AppScope(
          state: AppState(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: Container(
                key: const Key('box'),
                width: box,
                height: box,
                alignment: Alignment.center,
                child: AnimatedGameIcon(id: g.id, sprite: g.icon, clock: anim, pixel: 4),
              ),
            ),
          ),
        ),
      );
      final outer = tester.getRect(find.byKey(const Key('box'))).deflate(margin);
      for (var i = 0; i < 200; i++) {
        clock.value = i / 200;
        await tester.pump();
        final sprite = find.byType(PixelSprite);
        final rect = tester.getRect(sprite);
        // Rotation swings the corners out; take the worst case.
        final angle = (tester.widget<Transform>(find.byType(Transform).last).transform.storage[1]).abs();
        final grow = rect.longestSide * sin(asin(angle.clamp(0, 1))) / 2;
        final reach = rect.inflate(grow);
        expect(outer.contains(reach.topLeft) && outer.contains(reach.bottomRight), isTrue,
            reason: '${g.id} at t=${clock.value}: $reach is outside $outer');
      }
    });
  }
}

class _Driven extends Animation<double> with AnimationLazyListenerMixin, AnimationLocalListenersMixin,
    AnimationLocalStatusListenersMixin {
  _Driven(this.source);
  final ValueNotifier<double> source;

  @override
  double get value => source.value;
  @override
  AnimationStatus get status => AnimationStatus.forward;
  @override
  void didStartListening() => source.addListener(notifyListeners);
  @override
  void didStopListening() => source.removeListener(notifyListeners);
}
