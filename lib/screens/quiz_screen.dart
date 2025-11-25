import 'dart:math';
import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../services/question_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String category;
  const QuizScreen({required this.category, super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final QuestionService _service = QuestionService();

  List<QuestionModel> _questions = [];
  List<QuestionModel> _quiz = [];
  int _index = 0;
  int _score = 0;
  bool _loading = true;
  bool _answered = false;
  int? _selected;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() => _loading = true);
    _questions = await _service.getQuestionsByCategory(widget.category);
    _prepareQuiz();
  }

  void _prepareQuiz() {
    if (!mounted) return;

    if (_questions.isEmpty) {
      setState(() {
        _quiz = [];
        _loading = false;
      });
      return;
    }

    final rng = Random();
    _quiz = (List<QuestionModel>.from(_questions)..shuffle(rng)).take(10).toList();

    setState(() {
      _index = 0;
      _score = 0;
      _loading = false;
      _answered = false;
      _selected = null;
    });
  }

  void _selectOption(int i) {
    if (_answered) return;

    setState(() {
      _answered = true;
      _selected = i;
      if (_quiz[_index].answerIndex == i) _score++;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) _next();
    });
  }

  void _next() {
    if (_quiz.isEmpty) return;

    if (_index + 1 < _quiz.length) {
      setState(() {
        _index++;
        _answered = false;
        _selected = null;
      });
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            score: _score,
            total: _quiz.length,
            category: widget.category,
            onRestart: () {
              if (mounted) _prepareQuiz();
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_quiz.isEmpty) {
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

    final q = _quiz[_index];

    return Scaffold(
      appBar: AppBar(title: Text('Question ${_index + 1} / ${_quiz.length}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Barre de progression fixe en haut
            LinearProgressIndicator(
              value: (_index + (_answered ? 1 : 0)) / _quiz.length,
              minHeight: 8,
            ),
            const SizedBox(height: 18),

            // Centrage vertical du reste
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

                          if (_answered) {
                            if (_selected == i) {
                              bg = isCorrect
                                  ? Colors.green.shade200
                                  : Colors.red.shade200;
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
                              onPressed: () => _selectOption(i),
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
