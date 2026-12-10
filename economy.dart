import 'dart:math';

import 'package:flutter/foundation.dart';

import 'choice.dart';

class GameEconomy extends ChangeNotifier {
  GameEconomy._();

  static final GameEconomy instance = GameEconomy._();

  static const int startingCoins = 12;
  static const int luckyRoundCost = 4;
  static const int oddsUpgradeCost = 5;
  static const int oddsTransfer = 5;

  final Map<Choice, int> _odds = {
    Choice.rock: 34,
    Choice.paper: 33,
    Choice.scissors: 33,
  };

  int _coins = startingCoins;
  Choice? _luckyRoundMove;

  int get coins => _coins;
  Choice? get luckyRoundMove => _luckyRoundMove;
  Map<Choice, int> get odds => Map.unmodifiable(_odds);

  Map<Choice, int> get nextRoundOdds {
    final result = Map<Choice, int>.from(_odds);
    final weakenedMove = _luckyRoundMove;

    if (weakenedMove != null) {
      result[weakenedMove] = result[weakenedMove]! - 20;
      for (final choice in Choice.values) {
        if (choice != weakenedMove) {
          result[choice] = result[choice]! + 10;
        }
      }
    }

    return Map.unmodifiable(result);
  }

  bool canBuyLuckyRound(Choice move) {
    return _coins >= luckyRoundCost &&
        _luckyRoundMove == null &&
        _odds[move]! >= 20;
  }

  bool buyLuckyRound(Choice move) {
    if (!canBuyLuckyRound(move)) return false;

    _coins -= luckyRoundCost;
    _luckyRoundMove = move;
    notifyListeners();
    return true;
  }

  bool canBuyOddsTransfer(Choice from, Choice to) {
    return from != to &&
        _coins >= oddsUpgradeCost &&
        _odds[from]! >= oddsTransfer &&
        _odds[to]! <= 100 - oddsTransfer;
  }

  bool buyOddsTransfer(Choice from, Choice to) {
    if (!canBuyOddsTransfer(from, to)) return false;

    _coins -= oddsUpgradeCost;
    _odds[from] = _odds[from]! - oddsTransfer;
    _odds[to] = _odds[to]! + oddsTransfer;
    notifyListeners();
    return true;
  }

  void setOdds(Map<Choice, int> percentages) {
    final total = Choice.values.fold<int>(
      0,
      (sum, choice) => sum + (percentages[choice] ?? -1000),
    );

    if (total != 100 ||
        Choice.values.any(
          (choice) =>
              percentages[choice] == null ||
              percentages[choice]! < 0 ||
              percentages[choice]! > 100,
        )) {
      throw ArgumentError('CPU move chances must total 100%.');
    }

    _odds
      ..clear()
      ..addAll({
        for (final choice in Choice.values) choice: percentages[choice]!,
      });
    notifyListeners();
  }

  Choice rollCpuMove(Random random) {
    final probabilities = nextRoundOdds;
    final roll = random.nextInt(100);
    var cumulative = 0;

    for (final choice in Choice.values) {
      cumulative += probabilities[choice]!;
      if (roll < cumulative) {
        if (_luckyRoundMove != null) {
          _luckyRoundMove = null;
          notifyListeners();
        }
        return choice;
      }
    }

    throw StateError('CPU move chances must total 100%.');
  }

  void awardWin() {
    _coins++;
    notifyListeners();
  }
}

final gameEconomy = GameEconomy.instance;
