
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:nctu_app/l10n/app_localizations.dart';
import 'package:nctu_app/features/Authentication/presentation/providers/auth_provider.dart';

class DetailsStudent extends StatelessWidget {
  const DetailsStudent({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = context.read<AuthProvider>().user!;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screenBackground,
      appBar: AppBar(
        title: Text(l10n.myProfile),
        backgroundColor: colors.surface,
        foregroundColor: colors.primaryText,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          CircleAvatar(
            radius: 45,
            backgroundColor: colors.primaryGreen,
            child: Icon(
              Icons.person,
              size: 45,
              color: colors.onPrimary,
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: Text(
              student.fullName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.primaryText,
              ),
            ),
          ),

          const SizedBox(height: 28),

          _infoTile(l10n.fullName, student.fullName, l10n, colors),
          _infoTile(l10n.email, student.email, l10n, colors),
          _infoTile(l10n.phoneNumber, student.phone, l10n, colors),
          _infoTile(l10n.universityId, student.universityId, l10n, colors),
          _infoTile(l10n.studentCode, student.code, l10n, colors),

          const SizedBox(height: 30),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _signOut(context),
              icon: const Icon(Icons.logout_rounded),
              label: Text(
                l10n.signOut,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.danger.withOpacity(0.12),
                foregroundColor: colors.danger,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await context.read<AuthProvider>().signOut();

      if (!context.mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.LoginScreen,
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      final l10n = AppLocalizations.of(context)!;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.signOutFailed),
        ),
      );
    }
  }

  Widget _infoTile(
    String title,
    String value,
    AppLocalizations l10n,
    AppPalette colors,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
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
          const SizedBox(height: 6),
          Text(
            value.isEmpty ? l10n.notProvided : value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
