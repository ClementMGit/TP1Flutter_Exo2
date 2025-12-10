import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../data/models/question_model.dart';

class QuizProvider extends ChangeNotifier {
  List<QuestionModel> _quiz = [];
  int _index = 0;
  int _score = 0;
  bool _answered = false;
  int? _selected;
  bool _finished = false;

  // getters
  List<QuestionModel> get quiz => _quiz;
  int get index => _index;
  int get score => _score;
  bool get answered => _answered;
  int? get selected => _selected;
  bool get finished => _finished;
  QuestionModel? get currentQuestion => (_quiz.isNotEmpty && _index < _quiz.length) ? _quiz[_index] : null;
  int get total => _quiz.length;

  /// Prépare le quiz à partir d'une liste (appelé par ProxyProvider quand les questions arrivent)
  void prepareQuiz(List<QuestionModel> questions) {
    final same = _areListsSame(questions, _quiz);
    if (questions.isEmpty) {
      // clear quiz
      _quiz = [];
      _index = 0;
      _score = 0;
      _answered = false;
      _selected = null;
      _finished = false;
      notifyListeners();
      return;
    }

    if (same) {
      // si identique, ne rien faire (évite de réinitialiser si inutile)
      return;
    }

    final rng = Random();
    _quiz = (List<QuestionModel>.from(questions)..shuffle(rng)).take(10).toList();
    _index = 0;
    _score = 0;
    _answered = false;
    _selected = null;
    _finished = false;
    notifyListeners();
  }

  void selectOption(int i) {
    if (_answered || currentQuestion == null) return;

    _answered = true;
    _selected = i;
    if (currentQuestion!.answerIndex == i) _score++;
    notifyListeners();

    Future.delayed(const Duration(seconds: 1), () {
      _moveNextOrFinish();
    });
  }

  void _moveNextOrFinish() {
    if (_index + 1 < _quiz.length) {
      _index++;
      _answered = false;
      _selected = null;
      notifyListeners();
    } else {
      _finished = true;
      notifyListeners();
    }
  }

  void nextManually() {
    // utile si tu veux un bouton "suivant"
    if (_index + 1 < _quiz.length) {
      _index++;
      _answered = false;
      _selected = null;
      notifyListeners();
    } else {
      _finished = true;
      notifyListeners();
    }
  }

  void restart() {
    if (_quiz.isEmpty) return;
    final rng = Random();
    _quiz = (List<QuestionModel>.from(_quiz)..shuffle(rng)).take(_quiz.length).toList();
    _index = 0;
    _score = 0;
    _answered = false;
    _selected = null;
    _finished = false;
    notifyListeners();
  }

  bool _areListsSame(List<QuestionModel> a, List<QuestionModel> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }
}
