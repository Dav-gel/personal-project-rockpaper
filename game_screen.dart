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
const Color _card = Color(0xFFF7F3EA);
const Color _yellow = Color(0xFFFFC83D);

class GameScreen extends StatefulWidget {
  final GameDifficulty difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  int playerScore = 0;
  int computerScore = 0;
  int draws = 0;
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
    if (gameComplete) return;

    final computer = gameEconomy.rollCpuMove(_random);
    final playerWon = _playerBeats(choice, computer);

    setState(() {
      playerChoice = choice;
      detailText =
          '${choice.label.toUpperCase()} VS ${computer.label.toUpperCase()}';

      if (choice == computer) {
        statusText = 'DRAW';
        draws++;
        winStreak = 0;
      } else if (playerWon) {
        winStreak++;
        statusText = gameComplete ? 'LEVEL COMPLETE' : 'YOU WIN';
        playerScore++;
      } else {
        statusText = 'MACHINE WINS';
        computerScore++;
        winStreak = 0;
      }
    });

    if (playerWon) gameEconomy.awardWin();
  }

  bool _playerBeats(Choice player, Choice computer) {
    return (player == Choice.rock && computer == Choice.scissors) ||
        (player == Choice.paper && computer == Choice.rock) ||
        (player == Choice.scissors && computer == Choice.paper);
  }

  void resetGame() {
    setState(() {
      playerScore = 0;
      computerScore = 0;
      draws = 0;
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
              child: const Text(
                '3',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'THREE MOVES',
            style: TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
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

    return Expanded(
      child: Material(
        color: _card,
        shape: Border.all(color: _ink, width: playerChoice == choice ? 2.5 : 1),
        child: InkWell(
          onTap: gameComplete ? null : () => play(choice),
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
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _Score(
                              label: 'YOU',
                              value: playerScore,
                              align: CrossAxisAlignment.start,
                            ),
                          ),
                          const Text(
                            '/',
                            style: TextStyle(color: _grey, fontSize: 20),
                          ),
                          Expanded(
                            child: _Score(
                              label: 'DRAW',
                              value: draws,
                              align: CrossAxisAlignment.center,
                            ),
                          ),
                          const Text(
                            '/',
                            style: TextStyle(color: _grey, fontSize: 20),
                          ),
                          Expanded(
                            child: _Score(
                              label: 'MACHINE',
                              value: computerScore,
                              align: CrossAxisAlignment.end,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: _ink, height: 1),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 24,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: _card,
                          border: Border.all(color: _grey),
                        ),
                        child: Column(
                          children: [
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

class _Score extends StatelessWidget {
  final String label;
  final int value;
  final CrossAxisAlignment align;

  const _Score({required this.label, required this.value, required this.align});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _grey,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(
            color: _ink,
            fontSize: 44,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
