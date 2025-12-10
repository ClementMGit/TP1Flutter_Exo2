import 'package:flutter/material.dart';
import 'category_selection_screen.dart';
import 'quiz_screen.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final String category;
  final VoidCallback onRestart;

  const ResultScreen({
    required this.score,
    required this.total,
    required this.category,
    required this.onRestart,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total > 0 ? ((score / total) * 100).round() : 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Résultat')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 28),
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                child: Column(
                  children: [
                    Text('$score / $total',
                        style: const TextStyle(
                            fontSize: 42, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('$percent%', style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 18),
                    LinearProgressIndicator(value: percent / 100, minHeight: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                // Relancer le quiz via callback : onRestart re-prépare et recharge si besoin
                onRestart();
                // revenir sur l'écran quiz (remplacement pour actualiser)
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => QuizScreen(category: category)),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Relancer le quiz'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const CategorySelectionScreen()),
                );
              },
              icon: const Icon(Icons.home),
              label: const Text('Retour au menu'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
