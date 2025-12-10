import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/question_service.dart';
import '../../business_logic/blocs/question/question_bloc.dart';
import '../../business_logic/blocs/question/question_event.dart';
import '../../business_logic/blocs/quiz/quiz_bloc.dart';
import '../../presentation/screens/quiz_screen.dart';

class CategorySelectionScreen extends StatelessWidget {
  const CategorySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choisir une catégorie'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _CategoryCard(
              title: 'Culture web',
              subtitle: 'Technos, internet, culture numérique',
              color: Colors.blueAccent,
              categoryId: 'culture_web',
            ),
            const SizedBox(height: 16),
            _CategoryCard(
              title: 'Culture générale',
              subtitle: 'Histoire, science, société',
              color: Colors.teal,
              categoryId: 'culture_generale',
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final String categoryId;
  const _CategoryCard({required this.title, required this.subtitle, required this.color, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                      create: (_) => QuestionBloc(service: QuestionService())..add(LoadQuestions(categoryId))),
                  BlocProvider(create: (_) => QuizBloc())
                ],
                child: QuizScreen(category: categoryId),
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(radius: 28, backgroundColor: color, child: const Icon(Icons.quiz, color: Colors.white)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(subtitle, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios)
            ],
          ),
        ),
      ),
    );
  }
}
