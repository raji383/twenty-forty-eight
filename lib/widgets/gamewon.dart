import 'package:flutter/material.dart';

import '../models/colors.dart';

class GameWon extends StatelessWidget {
  final int score;
  final int bestScore;
  final VoidCallback onContinue;
  final VoidCallback onRestart;

  const GameWon({
    super.key,
    required this.score,
    required this.bestScore,
    required this.onContinue,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'You Win!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Score: $score',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Best: $bestScore',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: onRestart,
                    child: const Text('New Game'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: onContinue,
                    child: const Text('Keep Playing'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
