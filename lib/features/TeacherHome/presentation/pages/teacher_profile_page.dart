
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/l10n/app_localizations.dart';
import 'package:nctu_app/features/TeacherHome/presentation/pages/teacher_edit_profile_page.dart';
import 'package:provider/provider.dart';

import '../provider/teacher_home_provider.dart';

class TeacherProfilePage extends StatelessWidget {
  const TeacherProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TeacherHomeProvider>(
      builder: (context, provider, _) {
        final l10n = AppLocalizations.of(context)!;
        final profile = provider.profile;
        final colors = context.colors;

        return Scaffold(
          backgroundColor: colors.screenBackground,
          appBar: AppBar(
            title: Text(l10n.myProfile),
            centerTitle: true,
            backgroundColor: colors.screenBackground,
            foregroundColor: colors.primaryGreen,
            elevation: 0,
            actions: [
              if (profile != null)
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.editProfile,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: provider,
                          child: const TeacherEditProfilePage(),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          body: provider.isLoadingProfile
              ? Center(
                  child: CircularProgressIndicator(
                    color: colors.primaryGreen,
                  ),
                )
              : profile == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person_off_outlined,
                              size: 55,
                              color: colors.secondaryText,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              provider.error ?? l10n.unableToLoadProfile,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colors.secondaryText,
                              ),
                            ),
                            TextButton(
                              onPressed: provider.loadProfile,
                              child: Text(
                                l10n.retry,
                                style: TextStyle(
                                  color: colors.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      color: colors.primaryGreen,
                      onRefresh: provider.loadProfile,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        children: [
                          _profileHeader(
                            context,
                            profile.name,
                            profile.gender,
                            l10n,
                          ),
                          const SizedBox(height: 25),
                          _sectionTitle(context, l10n.personalInformation),
                          _infoCard(context, [
                            _infoTile(
                              context,
                              Icons.person_outline,
                              l10n.fullName,
                              profile.name,
                              l10n.notProvided,
                            ),
                            _infoTile(
                              context,
                              Icons.email_outlined,
                              l10n.emailAddress,
                              profile.email,
                              l10n.notProvided,
                            ),
                            _infoTile(
                              context,
                              Icons.phone_outlined,
                              l10n.phoneNumber,
                              profile.phone,
                              l10n.notProvided,
                            ),
                          ]),
                          const SizedBox(height: 22),
                          _sectionTitle(context, l10n.academicInformation),
                          _infoCard(context, [
                            _infoTile(
                              context,
                              Icons.badge_outlined,
                              l10n.universityId,
                              profile.universityId,
                              l10n.notProvided,
                            ),
                            _infoTile(
                              context,
                              Icons.numbers,
                              l10n.code,
                              profile.code,
                              l10n.notProvided,
                            ),
                            _infoTile(
                              context,
                              Icons.account_balance_outlined,
                              l10n.department,
                              profile.department,
                              l10n.notProvided,
                            ),
                            _infoTile(
                              context,
                              Icons.person_2_outlined,
                              l10n.gender,
                              profile.gender.toLowerCase() == 'female'
                                  ? l10n.female
                                  : l10n.male,
                              l10n.notProvided,
                            ),
                          ]),
                          const SizedBox(height: 22),
                          _sectionTitle(context, l10n.myCourses),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: _cardDecoration(context),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: profile.courses.isEmpty
                                  ? [
                                      Text(
                                        l10n.noCoursesAvailable,
                                        style: TextStyle(
                                          color: colors.secondaryText,
                                        ),
                                      ),
                                    ]
                                  : profile.courses.map((course) {
                                      return Chip(
                                        label: Text(course),
                                        backgroundColor:
                                            colors.neutral.withOpacity(0.35),
                                        side: BorderSide.none,
                                        labelStyle: TextStyle(
                                          color: colors.primaryGreen,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      );
                                    }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
        );
      },
    );
  }

  Widget _profileHeader(
    BuildContext context,
    String name,
    String gender,
    AppLocalizations l10n,
  ) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: colors.primaryGreen,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: colors.surface,
            child: Icon(
              gender.toLowerCase() == 'female'
                  ? Icons.face_3
                  : Icons.face_6,
              size: 48,
              color: colors.primaryGreen,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name.isEmpty
                ? l10n.teacherLabel
                : '${l10n.doctorPrefix} $name',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colors.surface,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.teacherAccount,
            style: TextStyle(
              color: colors.surface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: context.colors.primaryGreen,
        ),
      ),
    );
  }

  Widget _infoCard(BuildContext context, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: _cardDecoration(context),
      child: Column(children: children),
    );
  }

  Widget _infoTile(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    String notProvided,
  ) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Icon(icon, color: colors.primaryGreen, size: 23),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.secondaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? notProvided : value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration(BuildContext context) {
    final colors = context.colors;

    return BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: colors.neutral.withOpacity(0.5),
      ),
      boxShadow: [
        BoxShadow(
          color: colors.primaryText.withOpacity(0.035),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
