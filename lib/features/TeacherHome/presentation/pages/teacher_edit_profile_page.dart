import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/role_option.dart';
import 'package:provider/provider.dart';

import '../provider/teacher_home_provider.dart';

class TeacherEditProfilePage extends StatefulWidget {
  const TeacherEditProfilePage({super.key});

  @override
  State<TeacherEditProfilePage> createState() => _TeacherEditProfilePageState();
}

class _TeacherEditProfilePageState extends State<TeacherEditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _departmentController;
  final _courseController = TextEditingController();

  late String _gender; // 'male' | 'female'
  late final List<String> _courses;
  String? _extraError;

  @override
  void initState() {
    super.initState();
    final p = context.read<TeacherHomeProvider>().profile!;
    _nameController = TextEditingController(text: p.name);
    _phoneController = TextEditingController(text: p.phone);
    _departmentController = TextEditingController(text: p.department);
    _gender = p.gender.toLowerCase() == 'female' ? 'female' : 'male';
    _courses = List<String>.from(p.courses);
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
    final c = _courseController.text.trim();
    if (c.isEmpty) return;
    if (_courses.any((e) => e.toLowerCase() == c.toLowerCase())) {
      _courseController.clear();
      return;
    }
    setState(() {
      _courses.add(c);
      _extraError = null;
    });
    _courseController.clear();
  }

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();

    // كورس مكتوب ومتضافش بزرار +
    final pending = _courseController.text.trim();
    if (pending.isNotEmpty &&
        !_courses.any((e) => e.toLowerCase() == pending.toLowerCase())) {
      _courses.add(pending);
      _courseController.clear();
    }

    final formOk = _formKey.currentState!.validate();
    final err = _courses.isEmpty ? AppStrings.addAtLeastOneCourse : null;
    setState(() => _extraError = err);
    if (!formOk || err != null) return;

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
        const SnackBar(content: Text(AppStrings.profileUpdated)),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.updateError ?? AppStrings.updateFailed),
        ),
      );
    }
  }

  String? _required(String? v, String msg) =>
      (v?.trim() ?? '').isEmpty ? msg : null;

  InputDecoration _decoration(String label, IconData icon,
      {bool locked = false}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color),
        );

    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.secondaryText),
      prefixIcon: Icon(icon, color: AppColors.primaryGreen),
      suffixIcon: locked
          ? const Icon(Icons.lock_outline,
              color: AppColors.secondaryText, size: 20)
          : null,
      filled: true,
      fillColor: locked
          ? AppColors.neutral.withOpacity(0.3)
          : AppColors.surface,
      border: border(AppColors.neutral),
      enabledBorder: border(AppColors.neutral),
      disabledBorder: border(AppColors.neutral.withOpacity(0.6)),
      focusedBorder: border(AppColors.primaryGreen),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error),
    );
  }

  Widget _editableField({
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
      style: const TextStyle(color: AppColors.primaryText),
      decoration: _decoration(label, icon),
    );
  }

  Widget _lockedField(String label, IconData icon, String value) {
    return TextFormField(
      initialValue: value.isEmpty ? AppStrings.notProvided : value,
      enabled: false,
      style: const TextStyle(color: AppColors.secondaryText),
      decoration: _decoration(label, icon, locked: true),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, color: AppColors.secondaryText),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TeacherHomeProvider>();
    final profile = provider.profile!;
    final isUpdating = provider.isUpdating;

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      appBar: AppBar(
        title: const Text(AppStrings.editProfile),
        centerTitle: true,
        backgroundColor: AppColors.screenBackground,
        foregroundColor: AppColors.primaryGreen,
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
                  controller: _nameController,
                  label: AppStrings.fullName,
                  icon: Icons.person_outline,
                  validator: (v) => _required(v, AppStrings.enterFullName),
                ),
                const SizedBox(height: 14),
                _editableField(
                  controller: _phoneController,
                  label: AppStrings.phoneNumber,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return AppStrings.enterPhone;
                    if (v.length < 10) return AppStrings.enterValidPhone;
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _editableField(
                  controller: _departmentController,
                  label: AppStrings.department,
                  icon: Icons.account_balance_outlined,
                  validator: (v) => _required(v, AppStrings.enterDepartment),
                ),
                const SizedBox(height: 18),

                _label(AppStrings.selectGender),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RoleOption(
                        label: AppStrings.male,
                        icon: Icons.male,
                        selected: _gender == 'male',
                        onTap: () => setState(() => _gender = 'male'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: RoleOption(
                        label: AppStrings.femaleLabel,
                        icon: Icons.female,
                        selected: _gender == 'female',
                        onTap: () => setState(() => _gender = 'female'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                _label(AppStrings.coursesYouTeach),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _courseController,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _addCourse(),
                        style: const TextStyle(color: AppColors.primaryText),
                        decoration: _decoration(
                          AppStrings.courseHint,
                          Icons.menu_book_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _addCourse,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                      ),
                      icon: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),
                if (_courses.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _courses
                        .map(
                          (c) => Chip(
                            label: Text(c, style: const TextStyle(fontSize: 12)),
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: AppColors.neutral.withOpacity(0.6),
                            ),
                            onDeleted: () =>
                                setState(() => _courses.remove(c)),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (_extraError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _extraError!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                _label(AppStrings.fieldsLockedHint),
                const SizedBox(height: 10),
                _lockedField(
                  AppStrings.emailAddress,
                  Icons.email_outlined,
                  profile.email,
                ),
                const SizedBox(height: 14),
                _lockedField(
                  AppStrings.universityId,
                  Icons.badge_outlined,
                  profile.universityId,
                ),
                const SizedBox(height: 14),
                _lockedField(
                  AppStrings.code,
                  Icons.numbers,
                  profile.code,
                ),

                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isUpdating ? null : _onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      disabledBackgroundColor:
                          AppColors.primaryGreen.withOpacity(0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isUpdating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            AppStrings.save,
                            style: TextStyle(
                              color: Colors.white,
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