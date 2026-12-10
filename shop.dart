import 'dart:math';

import 'package:flutter/material.dart';

import 'choice.dart';
import 'economy.dart';

const Color _shopCream = Color(0xFFFFF6E6);
const Color _shopNavy = Color(0xFF22203A);
const Color _shopOrange = Color(0xFFF06A41);
const Color _shopMuted = Color(0xFF7A7585);

void openShop(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const Shop()));
}

class Shop extends StatefulWidget {
  const Shop({super.key});

  @override
  State<Shop> createState() => _ShopState();
}

class _ShopState extends State<Shop> {
  Choice _weakenedMove = Choice.rock;
  Choice _fromMove = Choice.rock;
  Choice _toMove = Choice.paper;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: gameEconomy,
      builder: (context, child) {
        final canBuyLucky = gameEconomy.canBuyLuckyRound(_weakenedMove);
        final canBuyTransfer = gameEconomy.canBuyOddsTransfer(
          _fromMove,
          _toMove,
        );
        final canBuyDoubleCoins = gameEconomy.canBuyDoubleCoins();
        final canBuyWinShield = gameEconomy.canBuyWinShield();
        final canBuyReveal = gameEconomy.canBuyReveal();

        return Scaffold(
          backgroundColor: _shopCream,
          appBar: AppBar(
            backgroundColor: _shopCream,
            foregroundColor: _shopNavy,
            title: const Text('Shop'),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Text(
                    '${gameEconomy.coins} coins',
                    style: const TextStyle(
                      color: _shopNavy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'ONE-TIME POWER-UP',
                style: TextStyle(
                  color: _shopOrange,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Lucky Round',
                style: TextStyle(
                  color: _shopNavy,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                gameEconomy.luckyRoundMove == null
                    ? 'For the next round, lower the CPU’s chance of one move by 20%. '
                          'The other two move chances each increase by 10%.'
                    : 'Lucky Round is ready. It will be used on your next move.',
                style: const TextStyle(color: _shopMuted),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Choice>(
                initialValue: _weakenedMove,
                decoration: const InputDecoration(
                  labelText: 'Lower the chance of',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final choice in Choice.values)
                    DropdownMenuItem(
                      value: choice,
                      child: Text(
                        '${choice.label} (${gameEconomy.odds[choice]}%)',
                      ),
                    ),
                ],
                onChanged: gameEconomy.luckyRoundMove == null
                    ? (choice) {
                        if (choice != null) {
                          setState(() => _weakenedMove = choice);
                        }
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canBuyLucky
                      ? () {
                          gameEconomy.buyLuckyRound(_weakenedMove);
                          _showMessage(
                            'Lucky Round purchased. It applies to your next move.',
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _shopOrange,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    gameEconomy.luckyRoundMove == null
                        ? 'Buy Lucky Round · ${GameEconomy.luckyRoundCost} coins'
                        : 'Lucky Round already active',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Double Coins',
                style: TextStyle(
                  color: _shopNavy,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                gameEconomy.doubleCoinsNextWin
                    ? 'Armed. Your next win will award 2 coins.'
                    : 'Earn 2 coins instead of 1 on your next win.',
                style: const TextStyle(color: _shopMuted),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canBuyDoubleCoins
                      ? () {
                          gameEconomy.buyDoubleCoins();
                          _showMessage(
                            'Double Coins armed. Your next win will award 2 coins.',
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _shopOrange,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    gameEconomy.doubleCoinsNextWin
                        ? 'Double Coins already active'
                        : 'Buy Double Coins · ${GameEconomy.doubleCoinsCost} coins',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Win Shield',
                style: TextStyle(
                  color: _shopNavy,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                gameEconomy.winShieldActive
                    ? 'Armed. One loss or draw will preserve your streak.'
                    : 'Protect your win streak from one loss or draw.',
                style: const TextStyle(color: _shopMuted),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canBuyWinShield
                      ? () {
                          gameEconomy.buyWinShield();
                          _showMessage(
                            'Win Shield armed. One draw or loss will preserve your streak.',
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _shopOrange,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    gameEconomy.winShieldActive
                        ? 'Win Shield already active'
                        : 'Buy Win Shield · ${GameEconomy.winShieldCost} coins',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Reveal Next Move',
                style: TextStyle(
                  color: _shopNavy,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                gameEconomy.revealedCpuMove == null
                    ? 'Reveal the CPU move for your next turn.'
                    : 'The next CPU move is ${gameEconomy.revealedCpuMove!.label}.',
                style: const TextStyle(color: _shopMuted),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canBuyReveal
                      ? () {
                          gameEconomy.buyReveal(Random());
                          _showMessage(
                            'Next CPU move revealed. Check the game screen.',
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _shopOrange,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    gameEconomy.revealedCpuMove == null
                        ? 'Buy Reveal · ${GameEconomy.revealCost} coins'
                        : 'Reveal already active',
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Divider(color: _shopNavy),
              const SizedBox(height: 20),
              const Text(
                'PERMANENT CPU ODDS',
                style: TextStyle(
                  color: _shopOrange,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Transfer 5 percentage points from one CPU move to another. '
                'These odds stay changed for the rest of this app session.',
                style: TextStyle(color: _shopMuted),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Choice>(
                initialValue: _fromMove,
                decoration: const InputDecoration(
                  labelText: 'Take chance from',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final choice in Choice.values)
                    DropdownMenuItem(
                      value: choice,
                      child: Text(
                        '${choice.label} (${gameEconomy.odds[choice]}%)',
                      ),
                    ),
                ],
                onChanged: (choice) {
                  if (choice != null) setState(() => _fromMove = choice);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Choice>(
                initialValue: _toMove,
                decoration: const InputDecoration(
                  labelText: 'Give chance to',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final choice in Choice.values)
                    DropdownMenuItem(
                      value: choice,
                      child: Text(
                        '${choice.label} (${gameEconomy.odds[choice]}%)',
                      ),
                    ),
                ],
                onChanged: (choice) {
                  if (choice != null) setState(() => _toMove = choice);
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canBuyTransfer
                      ? () {
                          gameEconomy.buyOddsTransfer(_fromMove, _toMove);
                          _showMessage(
                            'CPU odds updated permanently for this app session.',
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _shopNavy,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Buy odds change · '
                    '${GameEconomy.oddsUpgradeCost} coins',
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Current CPU chances',
                style: TextStyle(
                  color: _shopNavy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final choice in Choice.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(choice.label),
                  trailing: Text(
                    '${gameEconomy.odds[choice]}%',
                    style: const TextStyle(
                      color: _shopNavy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
