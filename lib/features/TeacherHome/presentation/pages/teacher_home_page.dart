import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/features/Class%20Management/presentation/pages/my_classes_page.dart';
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

  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  void _onCardTap(BuildContext context, TeacherMenuId id) {
    context.read<TeacherHomeProvider>().selectItem(id);

    switch (id) {
      case TeacherMenuId.myClasses:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MyClassesPage()),
        );
        break;
      case TeacherMenuId.startAttendance:
              Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SelectClassPage()),
        );
        break;
case TeacherMenuId.attendanceHistory:
  final teacherId = FirebaseAuth.instance.currentUser?.uid;

  if (teacherId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please login first.'),
      ),
    );
    break;
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AttendanceHistoryPage(
        teacherId: teacherId,
      ),
    ),
  );
  break;

      case TeacherMenuId.quizResults:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
   
return PopScope(
  canPop: false,
  onPopInvokedWithResult: (didPop, result) {
    if (didPop) return;

    SystemNavigator.pop();
  },
  child: Scaffold(
    backgroundColor: AppColors.screenBackground,
    body: SafeArea(
      child: Consumer<TeacherHomeProvider>(
        builder: (context, provider, _) {
          final displayName = provider.isLoadingProfile
              ? AppStrings.loading
              : (provider.name.isEmpty
                  ? AppStrings.teacher
                  : 'Dr. ${provider.name}');

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              TeacherHeader(
                greeting: _getGreeting(),
                name: displayName,
                roleLabel: AppStrings.teacher,
                gender: provider.gender,
              ),
              const SizedBox(height: 24),

              for (final item in provider.items) ...[
                AnimatedActionCard(
                  title: item.title,
                  subtitle: item.subtitle,
                  icon: TeacherHomePage._icons[item.id]!,
                  isActive: provider.activeId == item.id,
                  onTap: () => _onCardTap(context, item.id),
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
  }}