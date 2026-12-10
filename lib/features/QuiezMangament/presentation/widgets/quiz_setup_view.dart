import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/app_text_fields.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/quiz_generation_request.dart';
import '../providers/create_quiz_provider.dart';
import 'choice_chips_row.dart';

class QuizSetupView extends StatefulWidget {
  final String className;
  const QuizSetupView({super.key, required this.className});

  @override
  State<QuizSetupView> createState() => _QuizSetupViewState();
}

class _QuizSetupViewState extends State<QuizSetupView> {
  late final TextEditingController _titleController;
  late final TextEditingController _topicController;

  @override
  void initState() {
    super.initState();
    final provider = context.read<CreateQuizProvider>();
    _titleController = TextEditingController(text: provider.title);
    _topicController = TextEditingController(text: provider.topic);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final provider = context.read<CreateQuizProvider>();
    final success = await provider.start(
      title: _titleController.text,
      topic: _topicController.text,
    );

    // لو نجح، الخطوة اتبدلت والـ view ده اتشال
    if (!mounted || success) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? AppStrings.somethingWentWrong),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CreateQuizProvider>();
    final isAi = provider.source == QuestionSource.ai;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        SizedBox(
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 19,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              const Text(AppStrings.createQuiz, style: AppTextStyles.pageTitle),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(widget.className, style: AppTextStyles.greeting),
        ),
        const SizedBox(height: 22),

        AppTextField(
          controller: _titleController,
          hint: AppStrings.quizTitle,
          icon: Icons.quiz_outlined,
          textInputAction: TextInputAction.next,
        ),

        const _SectionLabel(AppStrings.howToAddQuestions),
        Row(
          children: [
            Expanded(
              child: _ModeCard(
                icon: Icons.auto_awesome_rounded,
                title: AppStrings.generateWithAi,
                subtitle: AppStrings.generateWithAiHint,
                selected: isAi,
                onTap: () => provider.setSource(QuestionSource.ai),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ModeCard(
                icon: Icons.edit_note_rounded,
                title: AppStrings.writeManually,
                subtitle: AppStrings.writeManuallyHint,
                selected: !isAi,
                onTap: () => provider.setSource(QuestionSource.manual),
              ),
            ),
          ],
        ),

        if (isAi) ...[
          const _SectionLabel(AppStrings.quizTopic),
          AppTextField(
            controller: _topicController,
            hint: AppStrings.quizTopicHint,
            icon: Icons.menu_book_outlined,
            maxLines: 3,
          ),
        ],

        const _SectionLabel(AppStrings.questionType),
        ChoiceChipsRow<QuizFormat>(
          items: QuizFormat.values,
          selected: provider.format,
          labelOf: _formatLabel,
          onSelected: provider.setFormat,
        ),

        if (isAi) ...[
          const _SectionLabel(AppStrings.difficulty),
          ChoiceChipsRow<QuizDifficulty>(
            items: QuizDifficulty.values,
            selected: provider.difficulty,
            labelOf: _difficultyLabel,
            onSelected: provider.setDifficulty,
          ),
        ],

        const _SectionLabel(AppStrings.numberOfQuestions),
        _CountStepper(
          value: provider.questionCountSetting,
          onChanged: provider.setQuestionCount,
        ),

        const _SectionLabel(AppStrings.quizDuration),
        ChoiceChipsRow<int>(
          items: CreateQuizProvider.durationOptions,
          selected: provider.durationMinutes,
          labelOf: (minutes) => '$minutes ${AppStrings.minutesShort}',
          onSelected: provider.setDuration,
        ),

        const SizedBox(height: 28),
        SizedBox(
          height: 49,
          child: ElevatedButton(
            onPressed: provider.isGenerating ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              disabledBackgroundColor:
                  AppColors.primaryGreen.withValues(alpha: 0.65),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: provider.isGenerating
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        AppStrings.generating,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  )
                : Text(
                    isAi
                        ? AppStrings.generateQuestions
                        : AppStrings.continueLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.surface,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  static String _formatLabel(QuizFormat format) => switch (format) {
        QuizFormat.mcq => AppStrings.typeMcq,
        QuizFormat.written => AppStrings.typeWritten,
        QuizFormat.mixed => AppStrings.typeMixed,
      };

  static String _difficultyLabel(QuizDifficulty difficulty) =>
      switch (difficulty) {
        QuizDifficulty.easy => AppStrings.difficultyEasy,
        QuizDifficulty.medium => AppStrings.difficultyMedium,
        QuizDifficulty.hard => AppStrings.difficultyHard,
      };
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(text, style: AppTextStyles.fieldLabel),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.iconBackground : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryGreen : AppColors.neutral,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primaryGreen, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _CountStepper({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          enabled: value > CreateQuizProvider.minQuestions,
          onTap: () => onChanged(value - 1),
        ),
        SizedBox(
          width: 64,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          enabled: value < CreateQuizProvider.maxQuestions,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(
            color: enabled ? AppColors.primaryGreen : AppColors.neutral,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? AppColors.primaryGreen : AppColors.neutral,
        ),
      ),
    );
  }
}