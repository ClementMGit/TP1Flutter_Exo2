import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/question_model.dart';

class QuestionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<QuestionModel>> getQuestionsByCategory(String categoryId) async {
    final snap = await _firestore
        .collection('questions')
        .where('category', isEqualTo: categoryId)
        .get();

    return snap.docs
        .map((d) => QuestionModel.fromMap(d.id, d.data()))
        .toList();
  }

  Future<void> addQuestion(QuestionModel question) async {
    await _firestore.collection('questions').add(question.toMap());
  }
}
