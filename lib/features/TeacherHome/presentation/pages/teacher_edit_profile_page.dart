
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/l10n/app_localizations.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/role_option.dart';
import 'package:provider/provider.dart';

import '../provider/teacher_home_provider.dart';

class TeacherEditProfilePage extends StatefulWidget {
  const TeacherEditProfilePage({super.key});

  @override
  State<TeacherEditProfilePage> createState() =>
      _TeacherEditProfilePageState();
}

class _TeacherEditProfilePageState extends State<TeacherEditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _departmentController;
  final _courseController = TextEditingController();

  late String _gender;
  late final List<String> _courses;
  String? _extraError;

  @override
  void initState() {
    super.initState();

    final profile = context.read<TeacherHomeProvider>().profile!;

    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
    _departmentController =
        TextEditingController(text: profile.department);

    _gender = profile.gender.toLowerCase() == 'female'
        ? 'female'
        : 'male';

    _courses = List<String>.from(profile.courses);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    _courseController.dispose();
    super.dispose();
  }

  void _addCourse() {
    final course = _courseController.text.trim();

    if (course.isEmpty) return;

    if (_courses.any(
      (item) => item.toLowerCase() == course.toLowerCase(),
    )) {
      _courseController.clear();
      return;
    }

    setState(() {
      _courses.add(course);
      _extraError = null;
    });

    _courseController.clear();
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();

    final l10n = AppLocalizations.of(context)!;

    // Add the course if the user typed it without pressing the add button.
    final pendingCourse = _courseController.text.trim();

    if (pendingCourse.isNotEmpty &&
        !_courses.any(
          (item) => item.toLowerCase() == pendingCourse.toLowerCase(),
        )) {
      _courses.add(pendingCourse);
      _courseController.clear();
    }

    final formOk = _formKey.currentState!.validate();

    final error = _courses.isEmpty
        ? l10n.addAtLeastOneCourse
        : null;

    setState(() {
      _extraError = error;
    });

    if (!formOk || error != null) return;

    final provider = context.read<TeacherHomeProvider>();

    final success = await provider.updateProfile(
      name: _nameController.text,
      phone: _phoneController.text,
      department: _departmentController.text,
      gender: _gender,
      courses: _courses,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.profileUpdated),
        ),
      );

      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.updateError ?? l10n.updateFailed,
          ),
        ),
      );
    }
  }

  String? _required(String? value, String message) {
    return (value?.trim() ?? '').isEmpty ? message : null;
  }

  InputDecoration _decoration(
    BuildContext context,
    String label,
    IconData icon, {
    bool locked = false,
  }) {
    final colors = context.colors;

    OutlineInputBorder border(Color color) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      );
    }

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: colors.secondaryText,
      ),
      prefixIcon: Icon(
        icon,
        color: colors.primaryGreen,
      ),
      suffixIcon: locked
          ? Icon(
              Icons.lock_outline,
              color: colors.secondaryText,
              size: 20,
            )
          : null,
      filled: true,
      fillColor: locked
          ? colors.neutral.withOpacity(0.3)
          : colors.surface,
      border: border(colors.neutral),
      enabledBorder: border(colors.neutral),
      disabledBorder: border(
        colors.neutral.withOpacity(0.6),
      ),
      focusedBorder: border(colors.primaryGreen),
      errorBorder: border(colors.error),
      focusedErrorBorder: border(colors.error),
    );
  }

  Widget _editableField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      validator: validator,
      style: TextStyle(
        color: context.colors.primaryText,
      ),
      decoration: _decoration(context, label, icon),
    );
  }

  Widget _lockedField(
    BuildContext context,
    String label,
    IconData icon,
    String value,
    String notProvided,
  ) {
    return TextFormField(
      initialValue: value.isEmpty ? notProvided : value,
      enabled: false,
      style: TextStyle(
        color: context.colors.secondaryText,
      ),
      decoration: _decoration(
        context,
        label,
        icon,
        locked: true,
      ),
    );
  }

  Widget _label(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        color: context.colors.secondaryText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final provider = context.watch<TeacherHomeProvider>();
    final profile = provider.profile!;
    final isUpdating = provider.isUpdating;

    return Scaffold(
      backgroundColor: colors.screenBackground,
      appBar: AppBar(
        title: Text(l10n.editProfile),
        centerTitle: true,
        backgroundColor: colors.screenBackground,
        foregroundColor: colors.primaryGreen,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _editableField(
                  context,
                  controller: _nameController,
                  label: l10n.fullName,
                  icon: Icons.person_outline,
                  validator: (value) {
                    return _required(
                      value,
                      l10n.enterFullName,
                    );
                  },
                ),
                const SizedBox(height: 14),
                _editableField(
                  context,
                  controller: _phoneController,
                  label: l10n.phoneNumber,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final phone = value?.trim() ?? '';

                    if (phone.isEmpty) {
                      return l10n.enterPhone;
                    }

                    if (phone.length < 10) {
                      return l10n.enterValidPhone;
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _editableField(
                  context,
                  controller: _departmentController,
                  label: l10n.department,
                  icon: Icons.account_balance_outlined,
                  validator: (value) {
                    return _required(
                      value,
                      l10n.enterDepartment,
                    );
                  },
                ),
                const SizedBox(height: 18),

                _label(context, l10n.selectGender),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RoleOption(
                        label: l10n.male,
                        icon: Icons.male,
                        selected: _gender == 'male',
                        onTap: () {
                          setState(() {
                            _gender = 'male';
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RoleOption(
                        label: l10n.female,
                        icon: Icons.female,
                        selected: _gender == 'female',
                        onTap: () {
                          setState(() {
                            _gender = 'female';
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                _label(context, l10n.coursesYouTeach),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _courseController,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _addCourse(),
                        style: TextStyle(
                          color: colors.primaryText,
                        ),
                        decoration: _decoration(
                          context,
                          l10n.courseHint,
                          Icons.menu_book_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _addCourse,
                      style: IconButton.styleFrom(
                        backgroundColor: colors.primaryGreen,
                      ),
                      icon: Icon(
                        Icons.add,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
                if (_courses.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _courses.map((course) {
                      return Chip(
                        label: Text(
                          course,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: colors.surface,
                        side: BorderSide(
                          color: colors.neutral.withOpacity(0.6),
                        ),
                        onDeleted: () {
                          setState(() {
                            _courses.remove(course);
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
                if (_extraError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _extraError!,
                    style: TextStyle(
                      color: colors.error,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                _label(context, l10n.fieldsLockedHint),
                const SizedBox(height: 10),
                _lockedField(
                  context,
                  l10n.emailAddress,
                  Icons.email_outlined,
                  profile.email,
                  l10n.notProvided,
                ),
                const SizedBox(height: 14),
                _lockedField(
                  context,
                  l10n.universityId,
                  Icons.badge_outlined,
                  profile.universityId,
                  l10n.notProvided,
                ),
                const SizedBox(height: 14),
                _lockedField(
                  context,
                  l10n.code,
                  Icons.numbers,
                  profile.code,
                  l10n.notProvided,
                ),

                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isUpdating ? null : _onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primaryGreen,
                      disabledBackgroundColor:
                          colors.primaryGreen.withOpacity(0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isUpdating
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          )
                        : Text(
                            l10n.save,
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
        ),
      ),
    );
  }
}
