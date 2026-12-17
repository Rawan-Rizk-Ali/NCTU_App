import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/l10n/app_localizations.dart';
import 'package:nctu_app/core/widgets/settings_button.dart';
import 'package:nctu_app/features/Class%20Management/presentation/pages/my_classes_page.dart';
import 'package:nctu_app/features/QuiezMangament/presentation/pages/select_class_for_results_page.dart';
import 'package:nctu_app/features/Sessions/presentation/pages/attendance_history_page.dart';
import 'package:nctu_app/features/Sessions/presentation/pages/select_class_page.dart';
import 'package:nctu_app/features/TeacherHome/data/repositories_impl/teacher_home_repository_impl.dart';
import 'package:nctu_app/features/TeacherHome/domain/use_cases/update_teacher_profile.dart';
import 'package:nctu_app/features/TeacherHome/presentation/provider/teacher_home_provider.dart';
import 'package:nctu_app/features/TeacherHome/presentation/widgets/teacher_bottom_nav.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/teacher_home_local_data_source.dart';
import '../../data/data_sources/teacher_profile_remote_data_source.dart';
import '../../domain/entities/teacher_menu_item.dart';
import '../../domain/use_cases/get_teacher_menu_items.dart';
import '../../domain/use_cases/get_teacher_profile.dart';
import '../widgets/animated_action_card.dart';
import '../widgets/teacher_header.dart';

class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});

  static const Map<TeacherMenuId, IconData> _icons = {
    TeacherMenuId.startAttendance: Icons.fact_check_outlined,
    TeacherMenuId.myClasses: Icons.groups_outlined,
    TeacherMenuId.attendanceHistory: Icons.event_note_outlined,
    TeacherMenuId.quizResults: Icons.bar_chart_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TeacherHomeProvider>(
      create: (_) {
        final repository = TeacherHomeRepositoryImpl(
          localDataSource: const TeacherHomeLocalDataSource(),
          remoteDataSource: TeacherProfileRemoteDataSource(),
        );

        return TeacherHomeProvider(
          getMenuItems: GetTeacherMenuItems(repository),
          getProfile: GetTeacherProfile(repository),
          updateProfile: UpdateTeacherProfile(repository),
        );
      },
      child: const _TeacherHomeView(),
    );
  }
}

class _TeacherHomeView extends StatelessWidget {
  const _TeacherHomeView();

  String _getGreeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return l10n.goodMorning;
    } else if (hour < 17) {
      return l10n.goodAfternoon;
    } else {
      return l10n.goodEvening;
    }
  }

  String _getMenuTitle(TeacherMenuId id, AppLocalizations l10n) {
    switch (id) {
      case TeacherMenuId.startAttendance:
        return l10n.startAttendance;
      case TeacherMenuId.myClasses:
        return l10n.myClasses;
      case TeacherMenuId.attendanceHistory:
        return l10n.attendanceHistory;
      case TeacherMenuId.quizResults:
        return l10n.quizResults;
    }
  }

  String _getMenuSubtitle(TeacherMenuId id, AppLocalizations l10n) {
    switch (id) {
      case TeacherMenuId.startAttendance:
        return l10n.startAttendanceSubtitle;
      case TeacherMenuId.myClasses:
        return l10n.manageYourClasses;
      case TeacherMenuId.attendanceHistory:
        return l10n.viewPastSessions;
      case TeacherMenuId.quizResults:
        return l10n.quizResultsSubtitle;
    }
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _onCardTap(
    BuildContext context,
    TeacherMenuId id,
    AppLocalizations l10n,
  ) {
    context.read<TeacherHomeProvider>().selectItem(id);

    switch (id) {
      case TeacherMenuId.myClasses:
        _push(context, const MyClassesPage());
        break;

      case TeacherMenuId.startAttendance:
        _push(context, const SelectClassPage());
        break;

      case TeacherMenuId.quizResults:
        _push(context, const SelectClassForResultsPage());
        break;

      case TeacherMenuId.attendanceHistory:
        final teacherId = FirebaseAuth.instance.currentUser?.uid;

        if (teacherId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.pleaseLoginFirst),
            ),
          );
          break;
        }

        _push(
          context,
          AttendanceHistoryPage(teacherId: teacherId),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: context.colors.screenBackground,
        body: SafeArea(
          child: Consumer<TeacherHomeProvider>(
            builder: (context, provider, _) {
              final displayName = provider.isLoadingProfile
                  ? l10n.loading
                  : (provider.name.isEmpty
                      ? l10n.teacher
                      : '${l10n.doctorPrefix} ${provider.name}');

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SettingsButton(),
                  ),
                  const SizedBox(height: 14),
                  TeacherHeader(
                    greeting: _getGreeting(l10n),
                    name: displayName,
                    roleLabel: l10n.teacher,
                    gender: provider.gender,
                  ),
                  const SizedBox(height: 24),
                  for (final item in provider.items) ...[
                    AnimatedActionCard(
                      title: _getMenuTitle(item.id, l10n),
                      subtitle: _getMenuSubtitle(item.id, l10n),
                      icon: TeacherHomePage._icons[item.id]!,
                      isActive: provider.activeId == item.id,
                      onTap: () => _onCardTap(context, item.id, l10n),
                    ),
                    const SizedBox(height: 22),
                  ],
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: Selector<TeacherHomeProvider, int>(
          selector: (_, p) => p.navIndex,
          builder: (context, navIndex, _) => TeacherBottomNav(
            currentIndex: navIndex,
            onTap: context.read<TeacherHomeProvider>().selectTab,
          ),
        ),
      ),
    );
  }
}