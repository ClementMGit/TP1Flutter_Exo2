import 'package:equatable/equatable.dart';
import '../../../data/models/question_model.dart';

abstract class QuizEvent extends Equatable {
  const QuizEvent();
  @override
  List<Object?> get props => [];
}

class StartQuiz extends QuizEvent {
  final List<QuestionModel> questions;
  const StartQuiz(this.questions);

  @override
  List<Object?> get props => [questions];
}

class SelectOption extends QuizEvent {
  final int index;
  const SelectOption(this.index);

  @override
  List<Object?> get props => [index];
}

class NextQuestion extends QuizEvent {}

class RestartQuiz extends QuizEvent {}
