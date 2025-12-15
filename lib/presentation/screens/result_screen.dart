import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import '../../data/services/question_service.dart';
import '../../business_logic/blocs/question/question_bloc.dart';
import '../../business_logic/blocs/question/question_event.dart';
import '../../business_logic/blocs/quiz/quiz_bloc.dart';

import '../widgets/user_app_bar.dart';
import '../widgets/score_card.dart';
import 'quiz_screen.dart';
import 'category_selection_screen.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final String category;

  const ResultScreen({
    required this.score,
    required this.total,
    required this.category,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    FirebaseAnalytics.instance.logEvent(
      name: 'quiz_finished',
      parameters: {
        'category': category,
        'score': score,
        'total': total,
      },
    );

    return Scaffold(
      appBar: const UserAppBar(title: 'Résultat'),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScoreCard(score: score, total: total),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Relancer le quiz'),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => MultiBlocProvider(
                        providers: [
                          BlocProvider(
                            create: (_) =>
                            QuestionBloc(
                              service: QuestionService(),
                            )..add(
                              LoadQuestions(category),
                            ),
                          ),
                          BlocProvider(
                            create: (_) => QuizBloc(),
                          ),
                        ],
                        child:
                        QuizScreen(category: category),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Text('Retour au menu'),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) =>
                      const CategorySelectionScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
