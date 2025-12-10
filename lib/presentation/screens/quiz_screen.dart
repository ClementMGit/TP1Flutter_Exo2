import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../business_logic/blocs/question/question_bloc.dart';
import '../../business_logic/blocs/question/question_event.dart';
import '../../business_logic/blocs/question/question_state.dart';
import '../../business_logic/blocs/quiz/quiz_bloc.dart';
import '../../business_logic/blocs/quiz/quiz_event.dart';
import '../../business_logic/blocs/quiz/quiz_state.dart';
import 'result_screen.dart';

class QuizScreen extends StatelessWidget {
  final String category;
  const QuizScreen({required this.category, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: BlocConsumer<QuestionBloc, QuestionState>(
        listener: (context, state) {
          if (state is QuestionLoaded) {
            context.read<QuizBloc>().add(StartQuiz(state.questions));
          }
        },
        builder: (context, state) {
          if (state is QuestionLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is QuestionError || state is QuestionInitial) {
            return Center(
              child: ElevatedButton(
                onPressed: () => context.read<QuestionBloc>().add(LoadQuestions(category)),
                child: const Text('Recharger'),
              ),
            );
          }
          return BlocBuilder<QuizBloc, QuizState>(
            builder: (context, quizState) {
              if (quizState.quiz.isEmpty) {
                return const Center(child: Text('Aucune question disponible'));
              }
              if (quizState.finished) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  Navigator.of(context).pushReplacement(MaterialPageRoute(
                    builder: (_) => ResultScreen(
                        score: quizState.score,
                        total: quizState.total,
                        category: category,
                        onRestart: () => context.read<QuizBloc>().add(RestartQuiz())),
                  ));
                });
                return const SizedBox.shrink();
              }

              final q = quizState.currentQuestion!;
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    LinearProgressIndicator(
                        value: (quizState.index + (quizState.answered ? 1 : 0)) / quizState.total,
                        minHeight: 8),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Center(
                        child: Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(q.text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 12),
                                ...List.generate(q.options.length, (i) {
                                  final isCorrect = q.answerIndex == i;
                                  Color? bg;
                                  if (quizState.answered) {
                                    if (quizState.selected == i) {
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
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      onPressed: () => context.read<QuizBloc>().add(SelectOption(i)),
                                      child: Align(alignment: Alignment.centerLeft, child: Text(q.options[i])),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
