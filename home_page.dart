import 'package:flutter/material.dart';

import 'choice.dart';
import 'difficulty.dart';
import 'economy.dart';
import 'game_screen.dart';
import 'modifier.dart';
import 'shop.dart';

const Color _cream = Color(0xFFFFF6E6);
const Color _navy = Color(0xFF22203A);
const Color _orange = Color(0xFFF06A41);
const Color _mutedText = Color(0xFF7A7585);
const Color _grayButton = Color(0xFFB8B3B1);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<void> _openModifiers() async {
    final percentages = await Navigator.push<Map<Choice, int>>(
      context,
      MaterialPageRoute(
        builder: (_) => Modifier(initialPercentages: gameEconomy.odds),
      ),
    );

    if (!mounted || percentages == null) return;
    gameEconomy.setOdds(percentages);
  }

  Future<void> _startGame() async {
    final difficulty = await Navigator.push<GameDifficulty>(
      context,
      MaterialPageRoute(builder: (_) => const DifficultySelectorPage()),
    );

    if (!mounted || difficulty == null) return;

    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => GameScreen(difficulty: difficulty)),
    );
  }

  void _showHowToPlay() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _cream,
        title: const Text('How to play'),
        content: const Text(
          'Choose rock, paper, or scissors. Rock beats scissors, '
          'scissors beats paper, and paper beats rock.\n\n'
          'Win consecutive rounds to complete your selected level. '
          'A draw or machine win resets your streak. You earn 1 coin '
          'for each win. Visit the shop for a one-time Lucky Round or '
          'permanent CPU odds changes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Stack(
        children: [
          const Positioned(top: 70, right: -10, child: _GhostHands()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 40),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _navy,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'HAND PLAY CLUB',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'A classic. With a twist.',
                            style: TextStyle(color: _mutedText, fontSize: 15),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'ROCK.\nPAPER.\nSCISSORS.',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              height: 0.95,
                              letterSpacing: -1.5,
                            ),
                          ),
                          const SizedBox(height: 28),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _HandTile(
                                color: Color(0xFFDDD8F3),
                                emoji: '✊',
                                asset: 'assets/images/rock.png',
                              ),
                              _HandTile(
                                color: Color(0xFFF4D3BD),
                                emoji: '✋',
                                asset: 'assets/images/paper.png',
                              ),
                              _HandTile(
                                color: Color(0xFFDDE5D4),
                                emoji: '✌️',
                                asset: 'assets/images/scissors.png',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Center(
                            child: Text(
                              'Three choices. One winner.',
                              style: TextStyle(color: _mutedText, fontSize: 15),
                            ),
                          ),
                          Center(
                            child: TextButton.icon(
                              onPressed: _showHowToPlay,
                              icon: const Icon(Icons.info_outline),
                              label: const Text('How to play'),
                              style: TextButton.styleFrom(
                                foregroundColor: _navy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _startGame,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _orange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size.fromHeight(58),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: Text(
                                        'Choose level',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: ElevatedButton(
                              onPressed: () => openShop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _navy,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(140, 50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                              child: const Text(
                                'Shop',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: TextButton(
                              onPressed: _openModifiers,
                              child: const Text(
                                'Modifiers',
                                style: TextStyle(color: _navy),
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Center(
                            child: Text(
                              'Rock beats scissors. You know the rest.',
                              style: TextStyle(color: _mutedText, fontSize: 12),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DifficultySelectorPage extends StatelessWidget {
  const DifficultySelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _navy,
        title: const Text('Choose a level'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final difficulty in GameDifficulty.values)
            Card(
              color: Colors.white,
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(
                  difficulty.label,
                  style: const TextStyle(
                    color: _navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(difficulty.description),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pop(context, difficulty),
              ),
            ),
        ],
      ),
    );
  }
}

class _HandTile extends StatelessWidget {
  final Color color;
  final String emoji;
  final String asset;

  const _HandTile({
    required this.color,
    required this.emoji,
    required this.asset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      alignment: Alignment.center,
      child: Image.asset(
        asset,
        width: 60,
        height: 60,
        errorBuilder: (context, error, stackTrace) =>
            Text(emoji, style: const TextStyle(fontSize: 44)),
      ),
    );
  }
}

class _GhostHands extends StatelessWidget {
  const _GhostHands();

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.10,
      child: Row(
        children: [
          Transform.rotate(
            angle: -0.2,
            child: const Text('✊', style: TextStyle(fontSize: 90)),
          ),
          Transform.rotate(
            angle: 0.15,
            child: const Text('✋', style: TextStyle(fontSize: 90)),
          ),
          Transform.rotate(
            angle: 0.3,
            child: const Text('✌️', style: TextStyle(fontSize: 90)),
          ),
        ],
      ),
    );
  }
}
