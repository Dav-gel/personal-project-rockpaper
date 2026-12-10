enum GameDifficulty {
  easy('Easy', 5),
  normal('Normal', 10),
  hard('Hard', 20),
  endless('Endless', null);

  const GameDifficulty(this.label, this.targetWins);

  final String label;
  final int? targetWins;

  String get description => targetWins == null
      ? 'Keep playing for as long as you like.'
      : 'Win $targetWins rounds in a row to finish.';
}
