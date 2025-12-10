import 'package:equatable/equatable.dart';
import '../../../data/models/question_model.dart';

abstract class QuestionState extends Equatable {
  const QuestionState();
  @override
  List<Object?> get props => [];
}

class QuestionInitial extends QuestionState {}

class QuestionLoading extends QuestionState {}

class QuestionLoaded extends QuestionState {
  final List<QuestionModel> questions;
  const QuestionLoaded(this.questions);

  @override
  List<Object?> get props => [questions];
}

class QuestionError extends QuestionState {}
