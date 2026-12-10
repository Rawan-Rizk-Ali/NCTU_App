import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:nctu_app/features/Authentication/presentation/widgets/app_text_fields.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class StudentSignUpScreen extends StatefulWidget {
  const StudentSignUpScreen({super.key});

  @override
  State<StudentSignUpScreen> createState() => _StudentSignUpScreenState();
}

class _StudentSignUpScreenState extends State<StudentSignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _universityIdController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _universityIdController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }


Future<void> _onSignUp() async {
  FocusScope.of(context).unfocus();

  if (!_formKey.currentState!.validate()) return;

  final auth = context.read<AuthProvider>();

  final success = await auth.signUpStudent(
    fullName: _nameController.text.trim(),
    email: _emailController.text.trim(),
    password: _passwordController.text,
    phone: _phoneController.text.trim(),
    universityId: _universityIdController.text.trim(),
    code: _codeController.text.trim(),
  );

  if (!mounted) return;

  if (success) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.studentHome,
      (route) => false,
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          auth.errorMessage ?? AppStrings.signUpFailed,
        ),
      ),
    );
  }
}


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
                        Icon(
                          Icons.school,
                          size: 48,
                          color: AppColors.primaryGreen,
                        ),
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
                    AppStrings.signUpToGetStarted,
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
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return AppStrings.enterFullName;
                      }
                      return null;
                    },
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
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return AppStrings.enterUniversityId;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _codeController,
                    hint: AppStrings.code,
                    icon: Icons.pin_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return AppStrings.enterCode;
                      }
                      return null;
                    },
                  ),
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