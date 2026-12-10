import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/app_text_fields.dart';
import 'package:provider/provider.dart';

import '../providers/create_quiz_provider.dart';
import 'question_editor_card.dart';

class QuizEditorView extends StatefulWidget {
  final String className;
  const QuizEditorView({super.key, required this.className});

  @override
  State<QuizEditorView> createState() => _QuizEditorViewState();
}

class _QuizEditorViewState extends State<QuizEditorView> {
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: context.read<CreateQuizProvider>().title,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    FocusScope.of(context).unfocus();

    final provider = context.read<CreateQuizProvider>();
    final success = await provider.publish(_titleController.text);

    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? AppStrings.quizPublished
                : (provider.errorMessage ?? AppStrings.quizPublishFailed),
          ),
        ),
      );

    if (success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isAi =
        context.read<CreateQuizProvider>().source == QuestionSource.ai;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverToBoxAdapter(child: _buildHeader(isAi)),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: _buildQuestions(),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          sliver: SliverToBoxAdapter(child: _buildFooter(context)),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isAi) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: context.read<CreateQuizProvider>().backToSetup,
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 19,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              const Text(
                AppStrings.reviewQuestions,
                style: AppTextStyles.pageTitle,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Center(child: Text(widget.className, style: AppTextStyles.greeting)),
        const SizedBox(height: 20),
        AppTextField(
          controller: _titleController,
          hint: AppStrings.quizTitle,
          icon: Icons.quiz_outlined,
        ),
        if (isAi) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.primaryGreen,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.aiReviewHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildQuestions() {
    return Selector<CreateQuizProvider, int>(
      selector: (_, provider) => provider.questionCount,
      builder: (context, count, child) {
        final provider = context.read<CreateQuizProvider>();
        final questions = provider.questions;

        return SliverList.builder(
          itemCount: questions.length,
          findChildIndexCallback: (key) {
            if (key is! ValueKey<int>) return null;
            final index = questions.indexWhere((q) => q.id == key.value);
            return index == -1 ? null : index;
          },
          itemBuilder: (context, index) {
            final draft = questions[index];
            return QuestionEditorCard(
              key: ValueKey<int>(draft.id),
              draft: draft,
              number: index + 1,
              canDelete: questions.length > 1,
              onDelete: () => provider.removeQuestion(draft),
            );
          },
        );
      },
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: context.read<CreateQuizProvider>().addQuestion,
            icon: const Icon(Icons.add_rounded, color: AppColors.primaryGreen),
            label: const Text(
              AppStrings.addQuestion,
              style: TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.primaryGreen),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Selector<CreateQuizProvider, bool>(
          selector: (_, provider) => provider.isSaving,
          builder: (context, isSaving, child) {
            return SizedBox(
              width: double.infinity,
              height: 49,
              child: ElevatedButton(
                onPressed: isSaving ? null : _publish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  disabledBackgroundColor:
                      AppColors.primaryGreen.withValues(alpha: 0.65),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      )
                    : const Text(
                        AppStrings.publishQuiz,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.surface,
                        ),
                      ),
              ),
            );
          },
        ),
      ],
    );
  }
}