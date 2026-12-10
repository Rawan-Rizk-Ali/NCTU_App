import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/classes_remote_data_source.dart';
import '../../data/repositories_impl/classes_repository_impl.dart';
import '../../domain/entities/class_entity.dart';
import '../../domain/use_cases/delete_class_usecase.dart';
import '../../domain/use_cases/update_class_usecase.dart';
import '../providers/class_settings_provider.dart';
import '../widgets/details_action_tile.dart';

class ClassSettingsPage extends StatelessWidget {
  final ClassEntity classEntity;
  const ClassSettingsPage({super.key, required this.classEntity});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ClassSettingsProvider>(
      create: (_) {
        final repo = ClassesRepositoryImpl(ClassesRemoteDataSource());
        return ClassSettingsProvider(
          classId: classEntity.id,
          updateClass: UpdateClassUseCase(repo),
          deleteClass: DeleteClassUseCase(repo),
        );
      },
      child: _ClassSettingsView(classEntity: classEntity),
    );
  }
}

class _ClassSettingsView extends StatelessWidget {
  final ClassEntity classEntity;
  const _ClassSettingsView({required this.classEntity});

  Future<void> _onUpdate(BuildContext context) async {
    final provider = context.read<ClassSettingsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.screenBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: _UpdateClassSheet(classEntity: classEntity),
      ),
    );

    if (saved == true && context.mounted) {
      messenger.showSnackBar(const SnackBar(content: Text('Class updated')));
      Navigator.of(context).pop(); // يرجع للتفاصيل وهي بتتحدث لوحدها
    }
  }

  Future<void> _onDelete(BuildContext context) async {
    final provider = context.read<ClassSettingsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete class?'),
        content: Text(
          '"${classEntity.name}" and all its students will be removed. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final ok = await provider.delete();
    if (ok) {
      messenger.showSnackBar(const SnackBar(content: Text('Class deleted')));
      navigator
        ..pop() // الإعدادات
        ..pop(); // التفاصيل ← يرجع لـ My Classes
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ClassSettingsProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.screenBackground,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Class Settings',
                            style: AppTextStyles.pageTitle),
                        const SizedBox(height: 4),
                        Text(classEntity.name,
                            style: AppTextStyles.greeting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                DetailsActionTile(
                  icon: Icons.edit_outlined,
                  title: 'Update Class',
                  onTap: () => _onUpdate(context),
                ),
                const SizedBox(height: 12),
                _DeleteTile(onTap: () => _onDelete(context)),
              ],
            ),
            if (isLoading)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withOpacity(0.15),
                  child: const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primaryGreen),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DeleteTile extends StatelessWidget {
  final VoidCallback onTap;
  const _DeleteTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.danger.withOpacity(0.4)),
        ),
        child: Row(
          children: const [
            Icon(Icons.delete_outline_rounded, color: AppColors.danger),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Delete Class',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.danger),
          ],
        ),
      ),
    );
  }
}

class _UpdateClassSheet extends StatefulWidget {
  final ClassEntity classEntity;
  const _UpdateClassSheet({required this.classEntity});

  @override
  State<_UpdateClassSheet> createState() => _UpdateClassSheetState();
}

class _UpdateClassSheetState extends State<_UpdateClassSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.classEntity.name);
  late final _levelController =
      TextEditingController(text: widget.classEntity.level);
  late final _descController =
      TextEditingController(text: widget.classEntity.description);

  @override
  void dispose() {
    _nameController.dispose();
    _levelController.dispose();
    _descController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 14, color: AppColors.secondaryText),
        filled: true,
        fillColor: Colors.white.withOpacity(0.6),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.primaryGreen.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      );

  Future<void> _onSave() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ClassSettingsProvider>();
    final ok = await provider.update(
      name: _nameController.text,
      level: _levelController.text,
      description: _descController.text,
    );

    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ClassSettingsProvider>().isLoading;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text('Update Class', style: AppTextStyles.pageTitle),
              ),
              const SizedBox(height: 20),
              const Text('Class Name', style: AppTextStyles.fieldLabel),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: _decoration('Class name'),
                validator: (v) => (v?.trim() ?? '').isEmpty
                    ? 'Enter the class name'
                    : null,
              ),
              const SizedBox(height: 14),
              const Text('Level', style: AppTextStyles.fieldLabel),
              const SizedBox(height: 6),
              TextFormField(
                controller: _levelController,
                textInputAction: TextInputAction.next,
                decoration: _decoration('e.g. Level 2 • Spring 2026'),
              ),
              const SizedBox(height: 14),
              const Text('Description (optional)',
                  style: AppTextStyles.fieldLabel),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: _decoration('Description'),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    disabledBackgroundColor:
                        AppColors.primaryGreen.withOpacity(0.6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Save Changes',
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
    );
  }
}