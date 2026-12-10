import 'package:flutter/material.dart';
import 'game_screen.dart';
import 'modifier.dart';
 
// Өнгөнүүд (Figma-н загвараас)
const Color _cream = Color(0xFFFFF6E6);
const Color _navy = Color(0xFF22203A);
const Color _orange = Color(0xFFF06A41);
const Color _mutedText = Color(0xFF7A7585);
const Color _grayButton = Color(0xFFB8B3B1);
 
class HomePage extends StatelessWidget {
  const HomePage({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Stack(
        children: [
          // Арын бүдэг гарууд (чимэглэл)
          const Positioned(
            top: 70,
            right: -10,
            child: _GhostHands(),
          ),
 
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
 
                  // "HAND PLAY CLUB" шошго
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
 
                  // Том гарчиг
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
 
                  // Гурван гарын зураг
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
                  const SizedBox(height: 28),
 
                  // "Let's play" товч
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GameScreen(),
                        ),
                      );
                    },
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
                                'Let’s play',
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
 
                  // Modifier товч
                  Center(
                    child: ElevatedButton(
                      onPressed: () => openModifier(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _grayButton,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(140, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      child: const Text(
                        'Modifiers',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
 
                  const Spacer(),
 
                  // Доод тайлбар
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
        ],
      ),
    );
  }
}
 
// Өнгөт дөрвөлжин дотор гарын дүрс.
// assets дотор зураг байвал түүнийг, байхгүй бол emoji харуулна.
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
 
// Арын бүдэг гурван гар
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
 