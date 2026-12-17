
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:nctu_app/l10n/app_localizations.dart';

import 'package:nctu_app/features/Class%20Management/data/data_sources/classes_remote_data_source.dart';
import 'package:nctu_app/features/Class%20Management/data/repositories_impl/classes_repository_impl.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/join_class_by_code_usecase.dart';

import 'package:provider/provider.dart';

import '../providers/join_class_provider.dart';

class JoinClassPage extends StatelessWidget {
  const JoinClassPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<JoinClassProvider>(
      create: (_) => JoinClassProvider(
        joinClassUseCase: JoinClassByCodeUseCase(
          ClassesRepositoryImpl(
            ClassesRemoteDataSource(),
          ),
        ),
      ),
      child: const _JoinClassView(),
    );
  }
}

class _JoinClassView extends StatefulWidget {
  const _JoinClassView();

  @override
  State<_JoinClassView> createState() => _JoinClassViewState();
}

class _JoinClassViewState extends State<_JoinClassView> {
  final _formKey = GlobalKey<FormState>();
  final _classCodeController = TextEditingController();

  @override
  void dispose() {
    _classCodeController.dispose();
    super.dispose();
  }

  // Join Class
  Future<void> _joinClass() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<JoinClassProvider>();

    if (provider.isLoading) return;

    final classEntity = await provider.joinClass(
      _classCodeController.text.trim(),
    );

    if (!mounted) return;

    if (classEntity != null) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.studentClassDetails,
        arguments: classEntity,
      );
    } else {
      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? l10n.somethingWentWrong,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final isLoading =
        context.watch<JoinClassProvider>().isLoading;

    return Scaffold(
      backgroundColor: colors.screenBackground,
      body: SafeArea(
        child: Stack(
          children: [
            const _JoinClassDecorations(),

            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                28,
                20,
                28,
                24,
              ),
              child: Column(
                children: [
                  _buildAppBar(context),

                  const SizedBox(height: 38),

                  Center(
                    child: _buildGraduationIcon(context),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    l10n.enterClassCode,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: colors.primaryText,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    l10n.toJoinTheClass,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: colors.secondaryText,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildClassCodeField(context),

                        const SizedBox(height: 18),

                        _buildJoinButton(isLoading, context),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Custom App Bar
  Widget _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return SizedBox(
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(30),
              child: SizedBox(
                width: 36,
                height: 42,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: colors.primaryText,
                ),
              ),
            ),
          ),

          Text(
            l10n.joinClass,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: colors.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  // Graduation Icon
  Widget _buildGraduationIcon(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 175,
      height: 165,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main Circle
          Container(
            width: 145,
            height: 145,
            decoration: BoxDecoration(
              color: colors.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.school_rounded,
              size: 90,
              color: colors.primaryGreen,
            ),
          ),

          // Decorative Rays
          Positioned(
            top: 7,
            right: 19,
            child: Transform.rotate(
              angle: 0.4,
              child: Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: colors.success.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),

          Positioned(
            top: 35,
            right: 5,
            child: Transform.rotate(
              angle: 1.3,
              child: Container(
                width: 4,
                height: 14,
                decoration: BoxDecoration(
                  color: colors.success.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),

          Positioned(
            top: 3,
            right: 43,
            child: Transform.rotate(
              angle: -0.4,
              child: Container(
                width: 4,
                height: 11,
                decoration: BoxDecoration(
                  color: colors.success.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Class Code Input
  Widget _buildClassCodeField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(
        minHeight: 53,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.neutral.withOpacity(0.65),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primaryText.withOpacity(0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 22,
            color: colors.primaryGreen,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: TextFormField(
              controller: _classCodeController,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _joinClass(),
              style: TextStyle(
                fontSize: 14,
                color: colors.primaryText,
              ),
              decoration: InputDecoration(
                hintText: l10n.classCodeHint,
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: colors.secondaryText,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isCollapsed: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.enterClassCodeRequired;
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  // Join Button
  Widget _buildJoinButton(bool isLoading, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return SizedBox(
      width: double.infinity,
      height: 49,
      child: ElevatedButton(
        onPressed: isLoading ? null : _joinClass,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primaryGreen,
          disabledBackgroundColor:
              colors.primaryGreen.withOpacity(0.65),
          foregroundColor: colors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.onPrimary,
                ),
              )
            : Text(
                l10n.join,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: colors.surface,
                ),
              ),
      ),
    );
  }
}

// Background Decorations
class _JoinClassDecorations extends StatelessWidget {
  const _JoinClassDecorations();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return IgnorePointer(
      child: Stack(
        children: [
          // Top Right Leaves
          Positioned(
            top: 35,
            right: -8,
            child: Transform.rotate(
              angle: -0.5,
              child: Icon(
                Icons.eco_rounded,
                size: 82,
                color: colors.secondaryText.withOpacity(0.12),
              ),
            ),
          ),

          // Bottom Left Leaves
          Positioned(
            bottom: 5,
            left: -8,
            child: Transform.rotate(
              angle: 0.5,
              child: Icon(
                Icons.eco_rounded,
                size: 78,
                color: colors.secondaryText.withOpacity(0.14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
