import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/quiz_ai_remote_data_source.dart';
import '../../data/data_sources/quizzes_remote_data_source.dart';
import '../../data/repositories_impl/quiz_generator_repository_impl.dart';
import '../../data/repositories_impl/quizzes_repository_impl.dart';
import '../../domain/use_cases/create_quiz_usecase.dart';
import '../../domain/use_cases/generate_quiz_questions_usecase.dart';
import '../providers/create_quiz_provider.dart';
import '../widgets/quiz_editor_view.dart';
import '../widgets/quiz_setup_view.dart';

class CreateQuizPage extends StatelessWidget {
  final String classId;
  final String className;

  const CreateQuizPage({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CreateQuizProvider>(
      create: (_) => CreateQuizProvider(
        classId: classId,
        createQuiz: CreateQuizUseCase(
          QuizzesRepositoryImpl(QuizzesRemoteDataSource()),
        ),
        generateQuestions: GenerateQuizQuestionsUseCase(
          QuizGeneratorRepositoryImpl(QuizAiRemoteDataSource()),
        ),
      ),
      child: _CreateQuizView(className: className),
    );
  }
}

class _CreateQuizView extends StatelessWidget {
  final String className;
  const _CreateQuizView({required this.className});

  @override
  Widget build(BuildContext context) {
    return Selector<CreateQuizProvider, CreateQuizStage>(
      selector: (_, provider) => provider.stage,
      builder: (context, stage, child) {
        final isSetup = stage == CreateQuizStage.setup;

        // في خطوة المراجعة، الرجوع بيودّي للـ Setup بدل ما يقفل الصفحة
        return PopScope(
          canPop: isSetup,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) context.read<CreateQuizProvider>().backToSetup();
          },
          child: Scaffold(
            backgroundColor: AppColors.screenBackground,
            body: SafeArea(
              child: isSetup
                  ? QuizSetupView(className: className)
                  : QuizEditorView(className: className),
            ),
          ),
        );
      },
    );
  }
}