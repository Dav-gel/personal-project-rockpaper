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
  static const int doubleCoinsCost = 3;
  static const int winShieldCost = 4;
  static const int revealCost = 3;

  final Map<Choice, int> _odds = {
    Choice.rock: 34,
    Choice.paper: 33,
    Choice.scissors: 33,
  };

  int _coins = startingCoins;
  Choice? _luckyRoundMove;
  bool _doubleCoinsNextWin = false;
  bool _winShieldActive = false;
  Choice? _revealedCpuMove;

  int get coins => _coins;
  Choice? get luckyRoundMove => _luckyRoundMove;
  bool get doubleCoinsNextWin => _doubleCoinsNextWin;
  bool get winShieldActive => _winShieldActive;
  Choice? get revealedCpuMove => _revealedCpuMove;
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
    _revealedCpuMove = null;
    notifyListeners();
    return true;
  }

  bool canBuyDoubleCoins() {
    return _coins >= doubleCoinsCost && !_doubleCoinsNextWin;
  }

  bool buyDoubleCoins() {
    if (!canBuyDoubleCoins()) return false;

    _coins -= doubleCoinsCost;
    _doubleCoinsNextWin = true;
    notifyListeners();
    return true;
  }

  bool canBuyWinShield() {
    return _coins >= winShieldCost && !_winShieldActive;
  }

  bool buyWinShield() {
    if (!canBuyWinShield()) return false;

    _coins -= winShieldCost;
    _winShieldActive = true;
    notifyListeners();
    return true;
  }

  bool canBuyReveal() {
    return _coins >= revealCost && _revealedCpuMove == null;
  }

  bool buyReveal(Random random) {
    if (!canBuyReveal()) return false;

    _coins -= revealCost;
    _revealedCpuMove = _rollFromOdds(nextRoundOdds, random);
    notifyListeners();
    return true;
  }

  bool consumeWinShield() {
    if (!_winShieldActive) return false;

    _winShieldActive = false;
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
    _revealedCpuMove = null;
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
    _revealedCpuMove = null;
    notifyListeners();
  }

  Choice _rollFromOdds(Map<Choice, int> probabilities, Random random) {
    final roll = random.nextInt(100);
    var cumulative = 0;

    for (final choice in Choice.values) {
      cumulative += probabilities[choice]!;
      if (roll < cumulative) {
        return choice;
      }
    }

    throw StateError('CPU move chances must total 100%.');
  }

  Choice rollCpuMove(Random random) {
    final revealedMove = _revealedCpuMove;
    if (revealedMove != null) {
      _revealedCpuMove = null;
      if (_luckyRoundMove != null) {
        _luckyRoundMove = null;
      }
      notifyListeners();
      return revealedMove;
    }

    final move = _rollFromOdds(nextRoundOdds, random);
    if (_luckyRoundMove != null) {
      _luckyRoundMove = null;
      notifyListeners();
    }
    return move;
  }

  void awardWin() {
    _coins += _doubleCoinsNextWin ? 2 : 1;
    _doubleCoinsNextWin = false;
    notifyListeners();
  }

  void resetCoins() {
    if (_coins == startingCoins) return;

    _coins = startingCoins;
    notifyListeners();
  }
}

final gameEconomy = GameEconomy.instance;
