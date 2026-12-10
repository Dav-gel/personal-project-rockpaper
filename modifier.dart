import 'package:flutter/material.dart';
import 'choice.dart';
 
// Өнгөнүүд (Figma-н загвараас)
const Color _cream = Color(0xFFFFF6E6);
const Color _navy = Color(0xFF22203A);
const Color _tile = Color(0xFFD9D9D9);
const Color _mutedText = Color(0xFF9A9A9A);
const Color _orange = Color(0xFFF06A41);
 
// Modifier хуудсыг нээж, хадгалсан магадлалыг computerOdds руу бичнэ.
// Нүүр хуудас болон тоглоомын хуудас хоёулаа үүнийг дуудна.
Future<void> openModifier(BuildContext context) async {
  final result = await Navigator.push<Map<Choice, int>>(
    context,
    MaterialPageRoute(
      builder: (context) => Modifier(initialPercentages: computerOdds.value),
    ),
  );
  if (result != null) {
    computerOdds.value = result;
  }
}
 
class Modifier extends StatefulWidget {
  final Map<Choice, int> initialPercentages;
 
  const Modifier({super.key, required this.initialPercentages});
 
  @override
  State<Modifier> createState() => _ModifierState();
}
 
class _ModifierState extends State<Modifier> {
  static const int slotCount = 4;
 
  int? selectedSlot;
 
  late final Map<Choice, TextEditingController> _percentageControllers;
  String? _percentageError;
 
  @override
  void initState() {
    super.initState();
    _percentageControllers = {
      for (final choice in Choice.values)
        choice: TextEditingController(
          text: widget.initialPercentages[choice].toString(),
        ),
    };
  }
 
  @override
  void dispose() {
    for (final controller in _percentageControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
 
  void initializePercentages() {
    for (final choice in Choice.values) {
      _percentageControllers[choice]!.text =
          widget.initialPercentages[choice].toString();
    }
  }
 
  void _savePercentages() {
    final percentages = <Choice, int>{};
    for (final choice in Choice.values) {
      final value = int.tryParse(_percentageControllers[choice]!.text);
      if (value == null || value < 0 || value > 100) {
        setState(() {
          _percentageError =
              'Enter a whole number from 0 to 100 for each move.';
        });
        return;
      }
      percentages[choice] = value;
    }
 
    final total = percentages.values.reduce((sum, value) => sum + value);
    if (total != 100) {
      setState(() {
        _percentageError = 'Percentages must total 100% (currently $total%).';
      });
      return;
    }
 
    Navigator.pop(context, percentages);
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Column(
          children: [
            // Дээд мөр: буцах сум + гарчиг
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 32),
                    color: _navy,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Modifiers',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const Divider(color: _navy, height: 1),
 
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // ---------- Компьютерын нүүдлийн магадлал ----------
                  const _SectionTitle('Computer move chances'),
                  const SizedBox(height: 4),
                  const _SubText(
                    'Set the chance of each move. The percentages must add up to 100%.',
                  ),
                  const SizedBox(height: 12),
                  for (final choice in Choice.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextField(
                        controller: _percentageControllers[choice],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: '${choice.label} (%)',
                          suffixText: '%',
                          filled: true,
                          fillColor: _tile,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  if (_percentageError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _percentageError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _savePercentages,
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Save chances',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
 
                  const SizedBox(height: 32),
 
                  // ---------- Modifier байрлуулах хэсэг ----------
                  const _SectionTitle('Modifier slots'),
                  const SizedBox(height: 4),
                  const _SubText('Place a modifier in a slot to use it in the game.'),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      for (int i = 0; i < slotCount; i++)
                        _ModifierSlot(
                          index: i,
                          selected: selectedSlot == i,
                          onTap: () => setState(() => selectedSlot = i),
                        ),
                    ],
                  ),
 
                  const SizedBox(height: 32),
 
                  // ---------- Тоглоомд хэрхэн нөлөөлөх ----------
                  const _SectionTitle('Effect on the game'),
                  const SizedBox(height: 12),
                  _EffectCard(slot: selectedSlot),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
class _SectionTitle extends StatelessWidget {
  final String text;
 
  const _SectionTitle(this.text);
 
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
 
class _SubText extends StatelessWidget {
  final String text;
 
  const _SubText(this.text);
 
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _mutedText,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
 
// Modifier-ийн нэг хоосон слот
class _ModifierSlot extends StatelessWidget {
  final int index;
  final bool selected;
  final VoidCallback onTap;
 
  const _ModifierSlot({
    required this.index,
    required this.selected,
    required this.onTap,
  });
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _tile,
          borderRadius: BorderRadius.circular(22),
          border: selected ? Border.all(color: _navy, width: 2) : null,
        ),
        // TODO: modifier орсон үед энд түүний дүрс/нэр гарна
        child: Text(
          'slot ${index + 1}',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
 
// Сонгосон слотын modifier тоглоомд хэрхэн нөлөөлөхийг харуулна
class _EffectCard extends StatelessWidget {
  final int? slot;
 
  const _EffectCard({required this.slot});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _tile,
        borderRadius: BorderRadius.circular(22),
      ),
      child: slot == null
          ? const Text(
              'Select a slot to see how its modifier changes the game.',
              style: TextStyle(fontSize: 14),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Slot ${slot! + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text('No modifier placed yet.'),
                const SizedBox(height: 12),
                const Text('Rules: —'),
                const Text('Score: —'),
                const Text('Computer: —'),
              ],
            ),
    );
  }
}
 