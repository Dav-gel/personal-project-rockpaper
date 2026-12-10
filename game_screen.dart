import 'dart:math';
import 'package:flutter/material.dart';
import 'choice.dart';
import 'modifier.dart';
import 'shop.dart';
 
// Өнгөнүүд (Figma-н загвараас)
const Color _bg = Color(0xFFEEE7DB);
const Color _ink = Color(0xFF111111);
const Color _red = Color(0xFFE8452C);
const Color _grey = Color(0xFF7C766D);
const Color _card = Color(0xFFF7F3EA);
const Color _yellow = Color(0xFFFFC83D);
 
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
 
  @override
  State<GameScreen> createState() => _GameScreenState();
}
 
class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
 
  int playerScore = 0;
  int computerScore = 0;
  int draws = 0;
 
  Choice? playerChoice;
  String statusText = 'CHOOSE A MOVE TO BEGIN';
  String? detailText;
 
  // SHOP товчны тоо (түр зуурын утга)
  final int coins = 12;
 
  Choice getRandomChoice() {
    final odds = computerOdds.value;
    final roll = _random.nextInt(100); // 0-99
    int sum = 0;
    for (final choice in Choice.values) {
      sum += odds[choice] ?? 0;
      if (roll < sum) return choice;
    }
    return Choice.scissors;
  }
 
  void play(Choice choice) {
    final computer = getRandomChoice();
 
    setState(() {
      playerChoice = choice;
      detailText =
          '${choice.label.toUpperCase()} VS ${computer.label.toUpperCase()}';
 
      if (choice == computer) {
        statusText = 'DRAW';
        draws++;
      } else if ((choice == Choice.rock && computer == Choice.scissors) ||
          (choice == Choice.paper && computer == Choice.rock) ||
          (choice == Choice.scissors && computer == Choice.paper)) {
        statusText = 'YOU WIN';
        playerScore++;
      } else {
        statusText = 'MACHINE WINS';
        computerScore++;
      }
    });
  }
 
  void resetGame() {
    setState(() {
      playerScore = 0;
      computerScore = 0;
      draws = 0;
      playerChoice = null;
      detailText = null;
      statusText = 'CHOOSE A MOVE TO BEGIN';
    });
  }
 
  // Дээд мөр: лого, гарчиг, SHOP, шинэчлэх
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          // Улаан тойрог дарахад нүүр хуудас руу буцна
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
                      '$coins',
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
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            color: _ink,
            onPressed: resetGame,
          ),
        ],
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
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
 
                      // Оноо: YOU / DRAW / MACHINE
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
 
                      // Төлөвийн хайрцаг
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 28,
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
 
                      Row(
                        children: [
                          for (final c in Choice.values) ...[
                            Expanded(
                              child: _MoveCard(
                                choice: c,
                                selected: playerChoice == c,
                                onTap: () => play(c),
                              ),
                            ),
                            if (c != Choice.scissors) const SizedBox(width: 10),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Pick a move. First to bragging rights wins.',
                        style: TextStyle(color: _grey, fontSize: 14),
                      ),
 
                      const Spacer(),
 
                      const Divider(color: _ink, height: 1),
                      const SizedBox(height: 10),
                      ValueListenableBuilder<Map<Choice, int>>(
                        valueListenable: computerOdds,
                        builder: (context, odds, child) => Text(
                          'CPU ODDS · ROCK ${odds[Choice.rock]}% · '
                          'PAPER ${odds[Choice.paper]}% · '
                          'SCISSORS ${odds[Choice.scissors]}%',
                          style: const TextStyle(
                            color: _grey,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.5,
                          ),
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
 
  const _Score({
    required this.label,
    required this.value,
    required this.align,
  });
 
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
 
class _MoveCard extends StatelessWidget {
  final Choice choice;
  final bool selected;
  final VoidCallback onTap;
 
  const _MoveCard({
    required this.choice,
    required this.selected,
    required this.onTap,
  });
 
  IconData get icon {
    switch (choice) {
      case Choice.rock:
        return Icons.hexagon_outlined;
      case Choice.paper:
        return Icons.description_outlined;
      case Choice.scissors:
        return Icons.content_cut;
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Material(
      color: _card,
      shape: Border.all(color: _ink, width: selected ? 2.5 : 1),
      child: InkWell(
        onTap: onTap,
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
    );
  }
}
 