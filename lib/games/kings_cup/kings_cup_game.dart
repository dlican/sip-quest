import 'dart:math';

import '../cards.dart';

class KingsRule {
  const KingsRule(this.title, this.description);
  final String title;
  final String description;

  KingsRule copyWith({String? title, String? description}) =>
      KingsRule(title ?? this.title, description ?? this.description);
}

/// The common house rules. Players can edit these in-game.
const Map<int, KingsRule> defaultKingsRules = {
  1: KingsRule('Hot Seat',
      'Everyone gets to ask you one question. Answer honestly, or take a penalty.'),
  2: KingsRule('Back to Back',
      'Pick two people to sit back to back. Everyone else asks questions like "Who is the better driver?" and both raise a hand if they think it is them. Exactly one hand up means they agree. Both or neither means they disagree, and the pair takes a penalty.'),
  3: KingsRule('Give Three', 'Hand out 3 penalties. Give them all to one person or split them up.'),
  4: KingsRule('Story Time',
      'Say one word to start a story. Going round, each person repeats the whole story so far and adds a word. Miss or mix up a word and take a penalty.'),
  5: KingsRule('Drive',
      'Hold an imaginary wheel and say "Vroom" while turning it left or right; the turn passes that way. "Skrrt" sends it back the other way. Fumble or freeze and take a penalty.'),
  6: KingsRule('Most Likely To',
      'Ask "Who\'s most likely to...?" On three, everyone points. Whoever gets the most fingers takes a penalty.'),
  7: KingsRule('Heaven', 'Last person to point to the sky takes a penalty.'),
  8: KingsRule('Mate', 'Pick a mate. Every time you take a penalty, they do too, until the next 8.'),
  9: KingsRule('Rhyme', 'Say a word. Go around rhyming. First to repeat or freeze takes a penalty.'),
  10: KingsRule('Thumb Master',
      'Until the next 10, you can put a finger on your nose at any time. Everyone must copy. Last to notice takes a penalty.'),
  11: KingsRule('Make a Rule', 'Invent a rule everyone must follow. Break it, take a penalty.'),
  12: KingsRule('Question Master',
      'Anyone who answers a question you ask takes a penalty, until the next Queen.'),
  13: KingsRule("King's Pot",
      'Add a penalty to the pot. Whoever draws the 4th King takes the whole pot.'),
};

enum KingsCupStatus { playing, fourthKing, deckEmpty }

/// Pure game logic, kept free of Flutter so it can be unit tested.
class KingsCupGame {
  KingsCupGame({required List<String> players, Random? random, Map<int, KingsRule>? rules})
      : _players = List.of(players),
        _random = random ?? Random(),
        rules = Map.of(rules ?? defaultKingsRules) {
    deck = Deck.standard(random: _random);
  }

  final List<String> _players;
  final Random _random;
  final Map<int, KingsRule> rules;

  late Deck deck;
  PlayingCard? current;
  final List<PlayingCard> drawn = [];
  final List<String> houseRules = [];
  int kingsDrawn = 0;
  int _turn = -1;
  String? questionMaster;
  String? thumbMaster;
  KingsCupStatus status = KingsCupStatus.playing;

  bool get hasPlayers => _players.isNotEmpty;

  /// Player who drew [current], or null when no players are set.
  String? get currentPlayer => hasPlayers && _turn >= 0 ? _players[_turn % _players.length] : null;

  /// Player who will draw next.
  String? get nextPlayer => hasPlayers ? _players[(_turn + 1) % _players.length] : null;

  KingsRule get currentRule => rules[current!.rank]!;

  PlayingCard? draw() {
    if (status != KingsCupStatus.playing || deck.isEmpty) return null;
    final c = deck.draw();
    _turn++;
    current = c;
    drawn.add(c);
    if (c.rank == 13) {
      kingsDrawn++;
      if (kingsDrawn == 4) status = KingsCupStatus.fourthKing;
    }
    if (c.rank == 12) questionMaster = currentPlayer;
    if (c.rank == 10) thumbMaster = currentPlayer;
    if (status == KingsCupStatus.playing && deck.isEmpty) status = KingsCupStatus.deckEmpty;
    return c;
  }

  void addHouseRule(String rule) {
    final r = rule.trim();
    if (r.isNotEmpty) houseRules.add(r);
  }
}
