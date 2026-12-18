import 'package:flutter/material.dart';
import 'package:wordle_clone/models/wordle_result.dart';

/// Virtual keyboard for mobile gameplay
class VirtualKeyboard extends StatelessWidget {
  final Function(String) onKeyTap;
  final VoidCallback onEnter;
  final VoidCallback onBackspace;
  final Map<String, WordlePositionResult> letterStates;

  const VirtualKeyboard({
    Key? key,
    required this.onKeyTap,
    required this.onEnter,
    required this.onBackspace,
    this.letterStates = const {},
  }) : super(key: key);

  static const List<List<String>> _keyboardLayout = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
    ['ENTER', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', '⌫'],
  ];

  Color _getKeyColor(String key, BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (!letterStates.containsKey(key.toLowerCase())) {
      return isDark ? Colors.grey[800]! : Colors.grey[300]!;
    }

    switch (letterStates[key.toLowerCase()]) {
      case WordlePositionResult.correct:
        return Colors.green;
      case WordlePositionResult.present:
        return Colors.orange;
      case WordlePositionResult.absent:
        return isDark ? Colors.grey[900]! : Colors.grey[400]!;
      default:
        return isDark ? Colors.grey[800]! : Colors.grey[300]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _keyboardLayout.map((row) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((key) {
                final isSpecial = key == 'ENTER' || key == '⌫';
                final width = isSpecial ? 57.0 : 33.0; // Reduced by 5%

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: SizedBox(
                    width: width,
                    height: 47.5, // Reduced by 5%
                    child: ElevatedButton(
                      onPressed: () {
                        if (key == 'ENTER') {
                          onEnter();
                        } else if (key == '⌫') {
                          onBackspace();
                        } else {
                          onKeyTap(key.toLowerCase());
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _getKeyColor(key, context),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: Text(
                        key,
                        style: TextStyle(
                          fontSize: isSpecial ? 11.4 : 15.2, // Reduced by 5%
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}
