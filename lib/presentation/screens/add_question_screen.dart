import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/question_model.dart';
import '../../data/services/question_service.dart';

class AddQuestionScreen extends StatefulWidget {
  final String category;
  const AddQuestionScreen({required this.category, super.key});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _categoryCtrl = TextEditingController();
  final _textCtrl = TextEditingController();
  final _optionsCtrl = List.generate(4, (_) => TextEditingController());
  int _answerIndex = 0;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _categoryCtrl.text = widget.category; // valeur par défaut si fournie
  }

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _error = "Vous devez être connecté pour ajouter une question.";
      });
      return;
    }

    if (_categoryCtrl.text.isEmpty ||
        _textCtrl.text.isEmpty ||
        _optionsCtrl.any((c) => c.text.isEmpty)) {
      setState(() {
        _error = "Veuillez remplir la catégorie, la question et toutes les options.";
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final q = QuestionModel(
        id: '',
        text: _textCtrl.text,
        options: _optionsCtrl.map((c) => c.text).toList(),
        answerIndex: _answerIndex,
        category: _categoryCtrl.text,
      );

      await QuestionService().addQuestion(q);
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _error = "Erreur lors de l'ajout de la question : $e";
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter une question')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            TextField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'Catégorie',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textCtrl,
              decoration: const InputDecoration(
                labelText: 'Question',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(4, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Radio<int>(
                      value: i,
                      groupValue: _answerIndex,
                      onChanged: (v) => setState(() => _answerIndex = v!),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _optionsCtrl[i],
                        decoration: InputDecoration(
                          labelText: 'Option ${i + 1}',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Enregistrer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
