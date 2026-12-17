
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/core/services/location_service.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/role_option.dart';
import 'package:nctu_app/features/Class%20Management/domain/entities/class_entity.dart';
import 'package:nctu_app/features/Sessions/presentation/widgets/quiz_picker_section.dart';
import 'package:provider/provider.dart';
import 'package:nctu_app/features/QuiezMangament/data/data_sources/quizzes_remote_data_source.dart';
import 'package:nctu_app/features/QuiezMangament/data/repositories_impl/quizzes_repository_impl.dart';
import 'package:nctu_app/features/QuiezMangament/domain/use_cases/watch_class_quizzes_usecase.dart';
import '../../data/data_sources/attendance_remote_data_source.dart';
import '../../data/repositories_impl/attendance_repository_impl.dart';
import '../../domain/entities/session_entity.dart';
import '../../domain/use_cases/start_session_usecase.dart';
import '../providers/start_attendance_provider.dart';
import 'live_session_page.dart';

class StartAttendancePage extends StatelessWidget {
  final ClassEntity classEntity;
  const StartAttendancePage({super.key, required this.classEntity});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StartAttendanceProvider>(
      create: (_) {
        final repo = AttendanceRepositoryImpl(AttendanceRemoteDataSource());
        return StartAttendanceProvider(
          classId: classEntity.id,
          startSession: StartSessionUseCase(repo, const LocationService()),
          watchQuizzes: WatchClassQuizzesUseCase(
            QuizzesRepositoryImpl(QuizzesRemoteDataSource()),
          ),
        );
      },
      child: _StartView(classEntity: classEntity),
    );
  }
}

class _StartView extends StatelessWidget {
  final ClassEntity classEntity;
  const _StartView({required this.classEntity});

  Future<void> _onStart(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final provider = context.read<StartAttendanceProvider>();
    final teacherId = context.read<AuthProvider>().user!.uid;
    final messenger = ScaffoldMessenger.of(context);

    final session = await provider.start(
      classId: classEntity.id,
      className: classEntity.name,
      teacherId: teacherId,
    );

    if (!context.mounted) return;

    if (session != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LiveSessionPage(session: session)),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<StartAttendanceProvider>();
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screenBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: colors.primaryText,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Start Attendance',
                      style: AppTextStyles.pageTitle.copyWith(
                        color: colors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      classEntity.name,
                      style: AppTextStyles.greeting.copyWith(
                        color: colors.secondaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 28),

            Text(
              'Mode',
              style: AppTextStyles.fieldLabel.copyWith(
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: RoleOption(
                    label: 'Punch-In',
                    icon: Icons.location_on_outlined,
                    selected: p.mode == SessionMode.punchIn,
                    onTap: () => p.setMode(SessionMode.punchIn),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RoleOption(
                    label: 'Quiz',
                    icon: Icons.quiz_outlined,
                    selected: p.mode == SessionMode.quiz,
                    onTap: () => p.setMode(SessionMode.quiz),
                  ),
                ),
              ],
            ),
            if (p.mode == SessionMode.quiz) ...[
              const SizedBox(height: 22),
              const QuizPickerSection(),
            ],
            const SizedBox(height: 22),

            Text(
              'Duration',
              style: AppTextStyles.fieldLabel.copyWith(
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            _ChoiceRow(
              values: const [1, 2, 5, 10],
              selected: p.durationMinutes,
              label: (v) => '$v min',
              onSelected: p.setDuration,
            ),
            const SizedBox(height: 22),

            Text(
              'Allowed radius',
              style: AppTextStyles.fieldLabel.copyWith(
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 8),
            _ChoiceRow(
              values: const [30, 50, 100],
              selected: p.radiusMeters,
              label: (v) => '$v m',
              onSelected: p.setRadius,
            ),
            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.neutral.withOpacity(0.6),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.my_location_rounded,
                    color: colors.primaryGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your current location will be used as the reference point.',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: p.isLoading ? null : () => _onStart(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primaryGreen,
                  disabledBackgroundColor:
                      colors.primaryGreen.withOpacity(0.6),
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: p.isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : Text(
                        'Start Session',
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  final List<int> values;
  final int selected;
  final String Function(int) label;
  final ValueChanged<int> onSelected;

  const _ChoiceRow({
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: values.map((v) {
        final isSel = v == selected;

        return ChoiceChip(
          label: Text(label(v)),
          selected: isSel,
          showCheckmark: false,
          onSelected: (_) => onSelected(v),
          selectedColor: colors.primaryGreen,
          backgroundColor: colors.surface,
          side: BorderSide(
            color: isSel
                ? colors.primaryGreen
                : colors.neutral.withOpacity(0.8),
          ),
          labelStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSel ? colors.onPrimary : colors.primaryText,
          ),
        );
      }).toList(),
    );
  }
}
