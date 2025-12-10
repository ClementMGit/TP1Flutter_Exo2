import 'package:equatable/equatable.dart';
import '../../../data/models/question_model.dart';

class QuizState extends Equatable {
  final List<QuestionModel> quiz;
  final int index;
  final int score;
  final bool answered;
  final int? selected;
  final bool finished;

  const QuizState({
    this.quiz = const [],
    this.index = 0,
    this.score = 0,
    this.answered = false,
    this.selected,
    this.finished = false,
  });

  QuizState copyWith({
    List<QuestionModel>? quiz,
    int? index,
    int? score,
    bool? answered,
    int? selected,
    bool? finished,
  }) {
    return QuizState(
      quiz: quiz ?? this.quiz,
      index: index ?? this.index,
      score: score ?? this.score,
      answered: answered ?? this.answered,
      selected: selected ?? this.selected,
      finished: finished ?? this.finished,
    );
  }

  QuestionModel? get currentQuestion =>
      (quiz.isNotEmpty && index < quiz.length) ? quiz[index] : null;

  int get total => quiz.length;

  @override
  List<Object?> get props => [quiz, index, score, answered, selected, finished];
}
