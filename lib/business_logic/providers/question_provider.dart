import 'package:flutter/foundation.dart';
import '../../data/models/question_model.dart';
import '../../data/services/question_service.dart';

class QuestionProvider extends ChangeNotifier {
  final QuestionService _service;

  QuestionProvider({QuestionService? service}) : _service = service ?? QuestionService();

  List<QuestionModel> _questions = [];
  bool _loading = false;
  String? _category;

  List<QuestionModel> get questions => _questions;
  bool get loading => _loading;
  String? get category => _category;

  Future<void> loadQuestions(String category) async {
    _category = category;
    _loading = true;
    notifyListeners();

    final result = await _service.getQuestionsByCategory(category);

    _questions = result;
    _loading = false;
    notifyListeners();
  }

  void clear() {
    _questions = [];
    _category = null;
    _loading = false;
    notifyListeners();
  }
}
