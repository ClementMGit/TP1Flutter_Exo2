import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../business_logic/providers/question_provider.dart';
import '../../business_logic/providers/quiz_provider.dart';
import 'result_screen.dart';

class QuizScreen extends StatelessWidget {
  final String category;
  const QuizScreen({required this.category, super.key});

  @override
  Widget build(BuildContext context) {
    final questionProv = Provider.of<QuestionProvider>(context);
    final quizProv = Provider.of<QuizProvider>(context);

    // Si quizProv signale qu'il est terminé, on navigue vers l'écran de résultat
    if (quizProv.finished) {
      // Utiliser addPostFrameCallback pour éviter navigation pendant build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              score: quizProv.score,
              total: quizProv.total,
              category: category,
              onRestart: () {
                quizProv.restart();
                // reload questions if needed:
                questionProv.loadQuestions(category);
              },
            ),
          ),
        );
      });
    }

    // Gestion des états de chargement / absence de questions
    if (questionProv.loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (quizProv.quiz.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Aucune question disponible pour cette catégorie.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = quizProv.currentQuestion!;

    return Scaffold(
      appBar: AppBar(title: Text('Question ${quizProv.index + 1} / ${quizProv.total}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (quizProv.index + (quizProv.answered ? 1 : 0)) / quizProv.total,
              minHeight: 8,
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Center(
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          q.text,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(q.options.length, (i) {
                          final opt = q.options[i];
                          final isCorrect = q.answerIndex == i;
                          Color? bg;

                          if (quizProv.answered) {
                            if (quizProv.selected == i) {
                              bg = isCorrect ? Colors.green.shade200 : Colors.red.shade200;
                            } else if (isCorrect) {
                              bg = Colors.green.shade100;
                            }
                          }

                          return Container(
                            margin: const EdgeInsets.only(top: 8),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: bg,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => quizProv.selectOption(i),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(opt),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
