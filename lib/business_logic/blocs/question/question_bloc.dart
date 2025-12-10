import 'package:flutter_bloc/flutter_bloc.dart';
import 'question_event.dart';
import 'question_state.dart';
import '../../../data/services/question_service.dart';

class QuestionBloc extends Bloc<QuestionEvent, QuestionState> {
  final QuestionService service;

  QuestionBloc({required this.service}) : super(QuestionInitial()) {
    on<LoadQuestions>(_onLoadQuestions);
  }

  Future<void> _onLoadQuestions(
      LoadQuestions event, Emitter<QuestionState> emit) async {
    emit(QuestionLoading());
    try {
      final questions = await service.getQuestionsByCategory(event.category);
      emit(QuestionLoaded(questions));
    } catch (_) {
      emit(QuestionError());
    }
  }
}
