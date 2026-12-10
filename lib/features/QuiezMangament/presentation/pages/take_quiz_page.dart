import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/quiz_taking_remote_data_source.dart';
import '../../data/repositories_impl/quiz_taking_repository_impl.dart';
import '../../domain/entities/quiz_entity.dart';
import '../../domain/entities/quiz_question_entity.dart';
import '../../domain/use_cases/submit_quiz_usecase.dart';
import '../providers/take_quiz_provider.dart';
import '../widgets/quiz_result_view.dart';

class TakeQuizPage extends StatelessWidget {
  final QuizEntity quiz;
  final String className;

  const TakeQuizPage({
    super.key,
    required this.quiz,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user!;

    return ChangeNotifierProvider<TakeQuizProvider>(
      create: (_) => TakeQuizProvider(
        quiz: quiz,
        studentId: user.uid,
        studentName: user.fullName,
        submitQuiz: SubmitQuizUseCase(
          QuizTakingRepositoryImpl(QuizTakingRemoteDataSource()),
        ),
      ),
      child: _TakeQuizView(className: className),
    );
  }
}

class _TakeQuizView extends StatelessWidget {
  final String className;
  const _TakeQuizView({required this.className});

  Future<void> _confirmLeave(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Leave quiz?'),
        content: const Text('Your answers will not be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Stay',
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Leave',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) Navigator.pop(context);
  }

  Future<void> _onSubmit(BuildContext context) async {
    final p = context.read<TakeQuizProvider>();
    final messenger = ScaffoldMessenger.of(context);
    await p.submit();
    if (p.error != null) {
      messenger.showSnackBar(SnackBar(content: Text(p.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TakeQuizProvider>();

    return PopScope(
      canPop: p.isFinished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.screenBackground,
        body: SafeArea(
          child: p.isFinished
              ? QuizResultView(
                  quiz: p.quiz,
                  submission: p.result!,
                  className: className,
                  onDone: () => Navigator.pop(context),
                )
              : _QuestionView(
                  className: className,
                  onSubmit: () => _onSubmit(context),
                ),
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  final String className;
  final VoidCallback onSubmit;

  const _QuestionView({required this.className, required this.onSubmit});

  String _mmss(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TakeQuizProvider>();
    final q = p.current;
    final lowTime = p.remaining.inSeconds <= 60;

    return Column(
      children: [
        // ===== الهيدر =====
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    className,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.pageTitle,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.quiz.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.greeting,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ===== رقم السؤال + التايمر =====
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Question ${p.index + 1} of ${p.total}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              Icon(
                Icons.timer_outlined,
                size: 16,
                color: lowTime ? AppColors.danger : AppColors.primaryGreen,
              ),
              const SizedBox(width: 4),
              Text(
                _mmss(p.remaining),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: lowTime ? AppColors.danger : AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (p.index + 1) / p.total,
              minHeight: 5,
              backgroundColor: AppColors.neutral.withOpacity(0.6),
              color: AppColors.primaryGreen,
            ),
          ),
        ),

        // ===== السؤال =====
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            children: [
              Text(
                q.text,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              if (q.type == QuizQuestionType.mcq)
                for (var i = 0; i < q.options.length; i++) ...[
                  _OptionTile(
                    letter: String.fromCharCode(65 + i),
                    text: q.options[i],
                    selected: p.answerFor(q.id) == i,
                    onTap: () =>
                        context.read<TakeQuizProvider>().selectOption(q.id, i),
                  ),
                  const SizedBox(height: 10),
                ]
              else
                _WrittenAnswer(
                  key: ValueKey(q.id),
                  initial: (p.answerFor(q.id) as String?) ?? '',
                  onChanged: (v) =>
                      context.read<TakeQuizProvider>().setText(q.id, v),
                ),
            ],
          ),
        ),

        // ===== الأزرار =====
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Row(
            children: [
              if (!p.isFirst) ...[
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: p.isSubmitting
                        ? null
                        : context.read<TakeQuizProvider>().previous,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Back',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: p.isSubmitting
                        ? null
                        : (p.isLast
                            ? onSubmit
                            : context.read<TakeQuizProvider>().next),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      disabledBackgroundColor:
                          AppColors.primaryGreen.withOpacity(0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: p.isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            p.isLast ? 'Submit' : 'Next',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String letter;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.primaryGreen
                : AppColors.neutral.withOpacity(0.8),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? Colors.white
                    : AppColors.primaryGreen.withOpacity(0.12),
              ),
              child: Text(
                letter,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryGreen,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: selected ? Colors.white : AppColors.primaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WrittenAnswer extends StatefulWidget {
  final String initial;
  final ValueChanged<String> onChanged;

  const _WrittenAnswer({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  @override
  State<_WrittenAnswer> createState() => _WrittenAnswerState();
}

class _WrittenAnswerState extends State<_WrittenAnswer> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      minLines: 5,
      maxLines: 10,
      decoration: InputDecoration(
        hintText: 'Write your answer here...',
        hintStyle:
            const TextStyle(fontSize: 14, color: AppColors.secondaryText),
        filled: true,
        fillColor: Colors.white.withOpacity(0.6),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primaryGreen.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen),
        ),
      ),
    );
  }
}