import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/question_model.dart';

class QuestionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<QuestionModel>> getQuestionsByCategory(String category) async {
    try {
      final snap = await _firestore
          .collection('questions')
          .where('category', isEqualTo: category)
          .get();

      return snap.docs
          .map((doc) => QuestionModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
