import 'dart:math';

import 'package:flutter/material.dart';

import 'choice.dart';
import 'difficulty.dart';
import 'economy.dart';
import 'shop.dart';

const Color _bg = Color(0xFFEEE7DB);
const Color _ink = Color(0xFF111111);
const Color _red = Color(0xFFE8452C);
const Color _grey = Color(0xFF7C766D);
const Color _yellow = Color(0xFFFFC83D);
const Color _purple = Color(0xFF7C4DFF);
const Color _cyan = Color(0xFF32D5C7);

class GameScreen extends StatefulWidget {
  final GameDifficulty difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  int hp = 20;
  int winStreak = 0;

  Choice? playerChoice;
  String statusText = 'CHOOSE A MOVE TO BEGIN';
  String? detailText;

  bool get gameComplete =>
      widget.difficulty.targetWins != null &&
      winStreak >= widget.difficulty.targetWins!;

  @override
  void initState() {
    super.initState();
    gameEconomy.addListener(_refreshEconomy);
  }

  @override
  void dispose() {
    gameEconomy.removeListener(_refreshEconomy);
    super.dispose();
  }

  void _refreshEconomy() {
    if (mounted) setState(() {});
  }

  void play(Choice choice) {
    if (gameComplete || hp == 0) return;

    final computer = gameEconomy.rollCpuMove(_random);
    final playerWon = _playerBeats(choice, computer);
    final target = widget.difficulty.targetWins;
    final levelCompleted =
        playerWon && target != null && winStreak + 1 >= target;
    final shieldProtected = !playerWon && gameEconomy.consumeWinShield();

    setState(() {
      playerChoice = choice;
      detailText =
          '${choice.label.toUpperCase()} VS ${computer.label.toUpperCase()}';

      if (choice == computer) {
        statusText = 'DRAW';
        if (!shieldProtected) {
          winStreak = 0;
          hp = (hp - 1).clamp(0, 20);
        }
      } else if (playerWon) {
        winStreak++;
        statusText = gameComplete ? 'LEVEL COMPLETE' : 'YOU WIN';
      } else {
        statusText = 'MACHINE WINS';
        if (!shieldProtected) {
          winStreak = 0;
          hp = (hp - 1).clamp(0, 20);
        }
      }
    });

    if (playerWon) gameEconomy.awardWin();
    final defeated = hp == 0;
    if (defeated || levelCompleted) {
      gameEconomy.resetCoins();
    }
    if (defeated) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const DefeatPage()),
      );
    }
    if (levelCompleted) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => VictoryPage(difficulty: widget.difficulty),
        ),
      );
    }
  }

  bool _playerBeats(Choice player, Choice computer) {
    return (player == Choice.rock && computer == Choice.scissors) ||
        (player == Choice.paper && computer == Choice.rock) ||
        (player == Choice.scissors && computer == Choice.paper);
  }

  void resetGame() {
    setState(() {
      hp = 20;
      winStreak = 0;
      playerChoice = null;
      detailText = null;
      statusText = 'CHOOSE A MOVE TO BEGIN';
    });
  }

  void _goBack() {
    Navigator.pop(context);
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: _goBack,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: _red,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'HP',
                style: TextStyle(
                  color: _grey,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              Text(
                '$hp / 20',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => openShop(context),
            child: Container(
              color: _ink,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'SHOP',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: _yellow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${gameEconomy.coins}',
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            color: _ink,
            onPressed: resetGame,
          ),
        ],
      ),
    );
  }

  Widget _moveCard(Choice choice) {
    final icon = switch (choice) {
      Choice.rock => Icons.hexagon_outlined,
      Choice.paper => Icons.description_outlined,
      Choice.scissors => Icons.content_cut,
    };
    final cardColor = switch (choice) {
      Choice.rock => const Color(0xFFDDD8F3),
      Choice.paper => const Color(0xFFFFD2A8),
      Choice.scissors => const Color(0xFFBDEDE1),
    };

    return Expanded(
      child: Material(
        color: cardColor,
        shape: Border.all(color: _ink, width: playerChoice == choice ? 2.5 : 1),
        child: InkWell(
          onTap: gameComplete || hp == 0 ? null : () => play(choice),
          child: SizedBox(
            height: 150,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '0${choice.index + 1}',
                    style: const TextStyle(color: _grey, fontSize: 10),
                  ),
                  const Spacer(),
                  Center(child: Icon(icon, size: 44, color: _ink)),
                  const Spacer(),
                  Text(
                    choice.label.toUpperCase(),
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final odds = gameEconomy.odds;
    final target = widget.difficulty.targetWins;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 24),
                      const Text(
                        'ROCK · PAPER · SCISSORS',
                        style: TextStyle(
                          color: _red,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'MAKE YOUR\nMOVE',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 52,
                          fontWeight: FontWeight.w900,
                          height: 0.95,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(color: _ink, height: 1),
                      const SizedBox(height: 20),
                      const Text(
                        'LATEST MOVE',
                        style: TextStyle(
                          color: _purple,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 24,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFF7E8), Color(0xFFE5F9F5)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _purple, width: 1.5),
                        ),
                        child: Column(
                          children: [
                            LinearProgressIndicator(
                              value: hp / 10,
                              minHeight: 10,
                              color: hp > 3 ? _cyan : _red,
                              backgroundColor: const Color(0x33FFFFFF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              statusText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: detailText == null ? _grey : _ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 3,
                              ),
                            ),
                            if (detailText != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                detailText!,
                                style: const TextStyle(
                                  color: _grey,
                                  fontSize: 11,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Text(
                              target == null
                                  ? 'WIN STREAK · $winStreak'
                                  : 'WIN STREAK · $winStreak / $target',
                              style: const TextStyle(
                                color: _grey,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                            if (target != null) ...[
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: (winStreak / target)
                                    .clamp(0.0, 1.0)
                                    .toDouble(),
                                color: _red,
                                backgroundColor: _bg,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _moveCard(Choice.rock),
                          const SizedBox(width: 10),
                          _moveCard(Choice.paper),
                          const SizedBox(width: 10),
                          _moveCard(Choice.scissors),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        target == null
                            ? 'Keep playing. Your streak has no limit.'
                            : 'Win $target in a row to finish.',
                        style: const TextStyle(color: _grey, fontSize: 14),
                      ),
                      if (gameEconomy.luckyRoundMove != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Lucky Round armed: CPU ${gameEconomy.luckyRoundMove!.label} '
                          'chance is reduced for your next move.',
                          style: const TextStyle(
                            color: _red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (gameEconomy.revealedCpuMove != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'NEXT CPU MOVE · ${gameEconomy.revealedCpuMove!.label.toUpperCase()}',
                          style: const TextStyle(
                            color: _red,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                      if (gameEconomy.doubleCoinsNextWin) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Double Coins armed: your next win earns 2 coins.',
                          style: TextStyle(
                            color: _red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (gameEconomy.winShieldActive) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Win Shield armed: one draw or loss will preserve your streak.',
                          style: TextStyle(
                            color: _red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const Spacer(),
                      const Divider(color: _ink, height: 1),
                      const SizedBox(height: 10),
                      Text(
                        'CPU ODDS · ROCK ${odds[Choice.rock]}% · '
                        'PAPER ${odds[Choice.paper]}% · '
                        'SCISSORS ${odds[Choice.scissors]}%',
                        style: const TextStyle(
                          color: _grey,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DefeatPage extends StatelessWidget {
  const DefeatPage({super.key});

  void _goToMainMenu(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.favorite_border, size: 96, color: _red),
              const SizedBox(height: 24),
              const Text(
                'OUT OF HP',
                style: TextStyle(
                  color: _ink,
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'The streak ended. Try a different strategy.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _grey,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton(
                  onPressed: () => _goToMainMenu(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Back to main menu',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VictoryPage extends StatelessWidget {
  final GameDifficulty difficulty;

  const VictoryPage({super.key, required this.difficulty});

  void _goToMainMenu(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events_outlined, size: 96, color: _red),
              const SizedBox(height: 24),
              const Text(
                'VICTORY',
                style: TextStyle(
                  color: _ink,
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${difficulty.label} level complete',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _grey,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton(
                  onPressed: () => _goToMainMenu(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Back to main menu',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
