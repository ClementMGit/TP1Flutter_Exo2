import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'quiz_event.dart';
import 'quiz_state.dart';
import '../../../data/models/question_model.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  QuizBloc() : super(const QuizState()) {
    on<StartQuiz>(_onStartQuiz);
    on<SelectOption>(_onSelectOption);
    on<NextQuestion>(_onNextQuestion);
    on<RestartQuiz>(_onRestartQuiz);
  }

  void _onStartQuiz(StartQuiz event, Emitter<QuizState> emit) {
    if (event.questions.isEmpty) {
      emit(const QuizState());
      return;
    }
    final rng = Random();
    final quiz = (List<QuestionModel>.from(event.questions)..shuffle(rng)).take(10).toList();
    emit(QuizState(quiz: quiz));
  }

  void _onSelectOption(SelectOption event, Emitter<QuizState> emit) {
    if (state.answered || state.currentQuestion == null) return;

    final isCorrect = state.currentQuestion!.answerIndex == event.index;
    emit(state.copyWith(
        answered: true,
        selected: event.index,
        score: isCorrect ? state.score + 1 : state.score));

    Future.delayed(const Duration(seconds: 1), () {
      add(NextQuestion());
    });
  }

  void _onNextQuestion(NextQuestion event, Emitter<QuizState> emit) {
    if (state.index + 1 < state.total) {
      emit(state.copyWith(index: state.index + 1, answered: false, selected: null));
    } else {
      emit(state.copyWith(finished: true));
    }
  }

  void _onRestartQuiz(RestartQuiz event, Emitter<QuizState> emit) {
    if (state.quiz.isEmpty) return;
    final rng = Random();
    final quiz = (List<QuestionModel>.from(state.quiz)..shuffle(rng)).toList();
    emit(QuizState(quiz: quiz));
  }
}
