import 'package:flutter/foundation.dart';
 
enum Choice { rock, paper, scissors }

final ValueNotifier<Map<Choice, int>> computerOdds =
    ValueNotifier<Map<Choice, int>>(<Choice, int>{
  Choice.rock: 34,
  Choice.paper: 33,
  Choice.scissors: 33,
});
 
extension ChoiceExtension on Choice {
  String get label {
    switch (this) {
      case Choice.rock:
        return 'Rock';
      case Choice.paper:
        return 'Paper';
      case Choice.scissors:
        return 'Scissors';
    }
  }
 
  String get emoji {
    switch (this) {
      case Choice.rock:
        return '✊';
      case Choice.paper:
        return '✋';
      case Choice.scissors:
        return '✌️';
    }
  }
}
 