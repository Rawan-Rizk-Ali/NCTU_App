
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:nctu_app/core/widgets/settings_button.dart';
import 'package:nctu_app/l10n/app_localizations.dart';

import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';

import 'package:provider/provider.dart';

import '../widgets/student_header.dart';
import '../widgets/student_home_card.dart';
import '../widgets/student_bottom_nav.dart';

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final user = auth.user;

        if (user == null && auth.isLoading) {
          return Scaffold(
            backgroundColor: colors.screenBackground,
            body: Center(
              child: CircularProgressIndicator(
                color: colors.primaryGreen,
              ),
            ),
          );
        }

        if (user == null) {
          return _buildLoginRequired(context);
        }

        if (user is! StudentEntity) {
          return Scaffold(
            backgroundColor: colors.screenBackground,
            body: Center(
              child: Text(
                l10n.student,
                style: TextStyle(color: colors.primaryText),
              ),
            ),
          );
        }

        return _StudentHomeContent(
          studentName: user.fullName,
        );
      },
    );
  }

  Widget _buildLoginRequired(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screenBackground,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(50),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 55,
                color: colors.primaryGreen,
              ),
              const SizedBox(height: 14),
              Text(
                l10n.signInToContinue,
                style: TextStyle(color: colors.primaryText),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.LoginScreen,
                    (route) => false,
                  );
                },
                child: Text(l10n.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentHomeContent extends StatelessWidget {
  final String studentName;

  const _StudentHomeContent({
    required this.studentName,
  });

  void _openClasses(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.studentClasses,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final displayName = studentName.trim().isEmpty
        ? l10n.student
        : studentName.trim();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: colors.screenBackground,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: SettingsButton(),
              ),

              const SizedBox(height: 14),

              StudentHeader(
                studentName: displayName,
              ),

              const SizedBox(height: 34),

              StudentHomeCard(
                icon: Icons.auto_stories_rounded,
                title: l10n.myClasses,
                subtitle: l10n.viewYourEnrolledClasses,
                onTap: () => _openClasses(context),
              ),

              const SizedBox(height: 14),

              StudentHomeCard(
                icon: Icons.edit_calendar_rounded,
                title: l10n.upcomingQuiz,
                subtitle: l10n.checkYourQuizSchedule,
                tint: const Color(0xFFE39A6B),
                onTap: () => _openClasses(context),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const StudentBottomNav(
          currentIndex: 0,
        ),
      ),
    );
  }
}
