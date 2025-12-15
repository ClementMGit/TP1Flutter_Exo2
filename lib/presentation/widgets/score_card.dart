import 'package:flutter/material.dart';

class ScoreCard extends StatelessWidget {
  final int score;
  final int total;

  const ScoreCard({
    required this.score,
    required this.total,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final percent =
    total > 0 ? ((score / total) * 100).round() : 0;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 28,
          horizontal: 18,
        ),
        child: Column(
          children: [
            Text(
              '$score / $total',
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('$percent%', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 18),
            LinearProgressIndicator(
              value: percent / 100,
              minHeight: 12,
            ),
          ],
        ),
      ),
    );
  }
}
