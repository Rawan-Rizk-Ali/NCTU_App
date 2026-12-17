
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/features/Class%20Management/presentation/widgets/semester_dropdown.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/classes_remote_data_source.dart';
import '../../data/repositories_impl/classes_repository_impl.dart';
import '../../domain/entities/level_options.dart';
import '../../domain/use_cases/create_class_usecase.dart';
import '../providers/create_class_provider.dart';
import '../widgets/class_form_field.dart';
import '../widgets/primary_loading_button.dart';

class CreateClassPage extends StatelessWidget {
  const CreateClassPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CreateClassProvider>(
      create: (_) => CreateClassProvider(
        createClass: CreateClassUseCase(
          ClassesRepositoryImpl(ClassesRemoteDataSource()),
        ),
      ),
      child: const _CreateClassView(),
    );
  }
}

class _CreateClassView extends StatefulWidget {
  const _CreateClassView();

  @override
  State<_CreateClassView> createState() => _CreateClassViewState();
}

class _CreateClassViewState extends State<_CreateClassView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CreateClassProvider>();
    final created = await provider.submit(
      name: _nameController.text,
      description: _descriptionController.text,
    );

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);

    if (created != null) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.classCreatedSuccess)),
      );
      Navigator.of(context).pop(created);
    } else if (provider.error != null) {
      messenger.showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screenBackground,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.createNewClass,
                    style: AppTextStyles.pageTitle.copyWith(
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 28),
                  ClassFormField(
                    label: AppStrings.className,
                    hint: AppStrings.classNameHint,
                    controller: _nameController,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? AppStrings.enterClassName
                        : null,
                  ),
                  const SizedBox(height: 20),
                  Selector<CreateClassProvider, String>(
                    selector: (_, p) => p.level,
                    builder: (context, level, _) => LevelDropdown(
                      label: AppStrings.level,
                      value: level,
                      options: LevelOptions.all,
                      onChanged: context.read<CreateClassProvider>().setLevel,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ClassFormField(
                    label: AppStrings.descriptionOptional,
                    hint: AppStrings.descriptionHint,
                    controller: _descriptionController,
                    maxLines: 4,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 28),
                  Selector<CreateClassProvider, bool>(
                    selector: (_, p) => p.isLoading,
                    builder: (_, isLoading, __) => PrimaryLoadingButton(
                      label: AppStrings.createClass,
                      isLoading: isLoading,
                      onPressed: _onSubmit,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      AppStrings.joinCodeWillBeGenerated,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.footnote.copyWith(
                        color: colors.secondaryText,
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
