import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../business_logic/blocs/question/question_bloc.dart';
import '../../business_logic/blocs/question/question_event.dart';
import '../../business_logic/blocs/question/question_state.dart';
import '../../business_logic/blocs/quiz/quiz_bloc.dart';
import '../../business_logic/blocs/quiz/quiz_event.dart';
import '../../business_logic/blocs/quiz/quiz_state.dart';

import '../widgets/user_app_bar.dart';
import '../widgets/quiz_option_button.dart';
import 'result_screen.dart';

class QuizScreen extends StatelessWidget {
  final String category;
  const QuizScreen({required this.category, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UserAppBar(title: 'Quiz'),
      body: BlocConsumer<QuestionBloc, QuestionState>(
        listener: (context, state) {
          if (state is QuestionLoaded) {
            context
                .read<QuizBloc>()
                .add(StartQuiz(state.questions));
          }
        },
        builder: (context, state) {
          if (state is QuestionLoading) {
            return const Center(
                child: CircularProgressIndicator());
          }

          return BlocBuilder<QuizBloc, QuizState>(
            builder: (context, quizState) {
              if (quizState.finished) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => ResultScreen(
                        score: quizState.score,
                        total: quizState.total,
                        category: category,
                      ),
                    ),
                  );
                });
                return const SizedBox.shrink();
              }

              final q = quizState.currentQuestion!;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LinearProgressIndicator(
                        value:
                        (quizState.index + 1) / quizState.total,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        q.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(q.options.length, (i) {
                        Color? bg;
                        if (quizState.answered) {
                          if (i == q.answerIndex) {
                            bg = Colors.green.shade200;
                          } else if (i ==
                              quizState.selected) {
                            bg = Colors.red.shade200;
                          }
                        }
                        return QuizOptionButton(
                          text: q.options[i],
                          backgroundColor: bg,
                          onPressed: () => context
                              .read<QuizBloc>()
                              .add(SelectOption(i)),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
