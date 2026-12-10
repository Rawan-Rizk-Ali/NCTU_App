import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/features/TeacherHome/presentation/pages/teacher_edit_profile_page.dart';
import 'package:provider/provider.dart';

import '../provider/teacher_home_provider.dart';

class TeacherProfilePage extends StatelessWidget {
  const TeacherProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TeacherHomeProvider>(
      builder: (context, provider, _) {
        final profile = provider.profile;

        return Scaffold(
          backgroundColor: AppColors.screenBackground,
          appBar: AppBar(
            title: const Text(AppStrings.myProfile),
            centerTitle: true,
            backgroundColor: AppColors.screenBackground,
            foregroundColor: AppColors.primaryGreen,
            elevation: 0,
                        actions: [
              if (profile != null)
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: AppStrings.editProfile,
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
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryGreen,
                  ),
                )
              : profile == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.person_off_outlined,
                              size: 55,
                              color: AppColors.secondaryText,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              provider.error ?? AppStrings.unableToLoadProfile,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.secondaryText,
                              ),
                            ),
                            TextButton(
                              onPressed: provider.loadProfile,
                              child: const Text(
                                AppStrings.tryAgain,
                                style: TextStyle(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.primaryGreen,
                      onRefresh: provider.loadProfile,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(20),
                        children: [
                          _profileHeader(profile.name, profile.gender),
                          const SizedBox(height: 25),

                          _sectionTitle(AppStrings.personalInformation),
                          _infoCard([
                            _infoTile(
                              Icons.person_outline,
                              AppStrings.fullName,
                              profile.name,
                            ),
                            _infoTile(
                              Icons.email_outlined,
                              AppStrings.emailAddress,
                              profile.email,
                            ),
                            _infoTile(
                              Icons.phone_outlined,
                              AppStrings.phoneNumber,
                              profile.phone,
                            ),
                          ]),

                          const SizedBox(height: 22),

                          _sectionTitle(AppStrings.academicInformation),
                          _infoCard([
                            _infoTile(
                              Icons.badge_outlined,
                              AppStrings.universityId,
                              profile.universityId,
                            ),
                            _infoTile(
                              Icons.numbers,
                              AppStrings.code,
                              profile.code,
                            ),
                            _infoTile(
                              Icons.account_balance_outlined,
                              AppStrings.department,
                              profile.department,
                            ),
                            _infoTile(
                              Icons.person_2_outlined,
                              AppStrings.gender,
                              profile.gender,
                            ),
                          ]),

                          const SizedBox(height: 22),

                          _sectionTitle(AppStrings.myCourses),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: _cardDecoration(),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: profile.courses.isEmpty
                                  ? [
                                      const Text(
                                        AppStrings.noCoursesAvailable,
                                        style: TextStyle(
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                    ]
                                  : profile.courses.map((course) {
                                      return Chip(
                                        label: Text(course),
                                        backgroundColor:
                                            AppColors.neutral.withOpacity(0.35),
                                        side: BorderSide.none,
                                        labelStyle: const TextStyle(
                                          color: AppColors.primaryGreen,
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

  Widget _profileHeader(String name, String gender) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.surface,
            child: Icon(
              gender.toLowerCase() == AppStrings.female
                  ? Icons.face_3
                  : Icons.face_6,
              size: 48,
              color: AppColors.primaryGreen,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name.isEmpty
                ? AppStrings.teacherLabel
                : '${AppStrings.doctorPrefix} $name',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            AppStrings.teacherAccount,
            style: TextStyle(color: AppColors.surface.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: _cardDecoration(),
      child: Column(children: children),
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryGreen, size: 23),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? AppStrings.notProvided : value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.neutral.withOpacity(0.5)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.035),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}