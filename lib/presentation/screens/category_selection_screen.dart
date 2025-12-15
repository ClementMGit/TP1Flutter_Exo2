import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/services/question_service.dart';
import '../../data/services/storage_service.dart';
import '../../business_logic/blocs/question/question_bloc.dart';
import '../../business_logic/blocs/question/question_event.dart';
import '../../business_logic/blocs/quiz/quiz_bloc.dart';

import '../widgets/category_card.dart';
import '../widgets/user_app_bar.dart';
import 'quiz_screen.dart';
import 'add_question_screen.dart';

class CategorySelectionScreen extends StatelessWidget {
  const CategorySelectionScreen({super.key});

  Future<void> _uploadAvatar() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final url =
    await StorageService().uploadAvatar(File(image.path), user.uid);
    await user.updatePhotoURL(url);
  }

  Future<void> _startQuiz(BuildContext context, String categoryId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('favorite_category', categoryId);

    await FirebaseAnalytics.instance.setUserProperty(
      name: 'favorite_category',
      value: categoryId,
    );

    await FirebaseAnalytics.instance.logEvent(
      name: 'category_selected',
      parameters: {'category': categoryId},
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
              QuestionBloc(service: QuestionService())
                ..add(LoadQuestions(categoryId)),
            ),
            BlocProvider(create: (_) => QuizBloc()),
          ],
          child: QuizScreen(category: categoryId),
        ),
      ),
    );
  }

  Future<void> _startShootMode(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final category =
        prefs.getString('favorite_category') ?? 'culture_generale';

    await FirebaseAnalytics.instance.logEvent(
      name: 'shoot_mode_started',
      parameters: {'category': category},
    );

    _startQuiz(context, category);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: UserAppBar(
        title: 'Catégories',
        extraActions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async =>
            await FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'shoot',
            onPressed: () => _startShootMode(context),
            icon: const Icon(Icons.flash_on),
            label: const Text('SHOOT'),
          ),
          const SizedBox(height: 12),
          if (user != null)
            FloatingActionButton(
              heroTag: 'add',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                    const AddQuestionScreen(category: ''),
                  ),
                );
              },
              child: const Icon(Icons.add),
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CategoryCard(
                title: 'Culture web',
                subtitle: 'Technos, internet, numérique',
                color: Colors.blueAccent,
                onTap: () =>
                    _startQuiz(context, 'culture_web'),
              ),
              const SizedBox(height: 16),
              CategoryCard(
                title: 'Culture générale',
                subtitle: 'Histoire, science, société',
                color: Colors.teal,
                onTap: () =>
                    _startQuiz(context, 'culture_generale'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
