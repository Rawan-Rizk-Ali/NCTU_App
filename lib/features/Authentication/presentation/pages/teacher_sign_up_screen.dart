import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/app_text_fields.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/role_option.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class TeacherSignUpScreen extends StatefulWidget {
  const TeacherSignUpScreen({super.key});

  @override
  State<TeacherSignUpScreen> createState() => _TeacherSignUpScreenState();
}

class _TeacherSignUpScreenState extends State<TeacherSignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _universityIdController = TextEditingController();
  final _codeController = TextEditingController();
  final _departmentController = TextEditingController();
  final _courseController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _gender; 
  final List<String> _courses = [];
  String? _extraError; 

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _universityIdController.dispose();
    _codeController.dispose();
    _departmentController.dispose();
    _courseController.dispose();
    _passwordController.dispose();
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

  Future<void> _onSignUp() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState!.validate();

    final pending = _courseController.text.trim();
    if (pending.isNotEmpty &&
        !_courses.any((e) => e.toLowerCase() == pending.toLowerCase())) {
      _courses.add(pending);
      _courseController.clear();
    }

    String? err;
    if (_gender == null) {
      err = 'Please select your gender';
    } else if (_courses.isEmpty) {
      err = 'Add at least one course';
    }
    setState(() => _extraError = err);
    if (!formOk || err != null) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.signUpTeacher(
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      phone: _phoneController.text,
      universityId: _universityIdController.text,
      code: _codeController.text,
      department: _departmentController.text,
      gender: _gender!,
      courses: _courses,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.teacherHome, (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? AppStrings.signUpFailed)),
      );
    }
  }

  String? _required(String? v, String msg) =>
      (v?.trim() ?? '').isEmpty ? msg : null;

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: const [
                        Icon(Icons.school,
                            size: 48, color: AppColors.primaryGreen),
                        SizedBox(height: 4),
                        Text(
                          AppStrings.universityName,
                          style: TextStyle(
                            fontSize: 40,
                            color: AppColors.primaryGreen,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          AppStrings.appName,
                          style: TextStyle(
                            fontSize: 14,
                            letterSpacing: 2,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    AppStrings.createAccount,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sign up as a teacher to get started',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 22),

                  AppTextField(
                    controller: _nameController,
                    hint: AppStrings.fullName,
                    icon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (v) => _required(v, AppStrings.enterFullName),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _emailController,
                    hint: AppStrings.email,
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return AppStrings.enterEmail;
                      if (!v.contains('@') || !v.contains('.')) {
                        return AppStrings.enterValidEmail;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _phoneController,
                    hint: AppStrings.phoneNumber,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final v = value?.trim() ?? '';
                      if (v.isEmpty) return AppStrings.enterPhone;
                      if (v.length < 10) return AppStrings.enterValidPhone;
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _universityIdController,
                    hint: AppStrings.universityId,
                    icon: Icons.badge_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        _required(v, AppStrings.enterUniversityId),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _codeController,
                    hint: AppStrings.code,
                    icon: Icons.pin_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (v) => _required(v, AppStrings.enterCode),
                  ),
                  const SizedBox(height: 14),

                  // ===== حقول المدرس =====
                  AppTextField(
                    controller: _departmentController,
                    hint: 'Department',
                    icon: Icons.account_balance_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (v) => _required(v, 'Enter your department'),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Gender',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: RoleOption(
                          label: 'Male',
                          icon: Icons.male,
                          selected: _gender == 'male',
                          onTap: () => setState(() {
                            _gender = 'male';
                            _extraError = null;
                          }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RoleOption(
                          label: 'Female',
                          icon: Icons.female,
                          selected: _gender == 'female',
                          onTap: () => setState(() {
                            _gender = 'female';
                            _extraError = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Courses you teach',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _courseController,
                          hint: 'e.g. Mobile Programming',
                          icon: Icons.menu_book_outlined,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _addCourse(),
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
                              label: Text(c,
                                  style: const TextStyle(fontSize: 12)),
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
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 14),

                  AppTextField(
                    controller: _passwordController,
                    hint: AppStrings.password,
                    icon: Icons.lock_outline,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _onSignUp(),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.enterPassword;
                      }
                      if (value.length < 6) return AppStrings.passwordTooShort;
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _onSignUp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        disabledBackgroundColor:
                            AppColors.primaryGreen.withOpacity(0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              AppStrings.createAccount,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          AppStrings.alreadyHaveAccount,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.of(context)
                                  .popUntil((r) => r.isFirst),
                          child: const Text(
                            AppStrings.login,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      AppStrings.brandFooter,
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}