import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/core/constant/app_strings.dart';
import 'package:nctu_app/core/constant/app_text_style.dart';
import 'package:nctu_app/core/routes/app_routes.dart';
import 'package:provider/provider.dart';

import '../../data/data_sources/classes_remote_data_source.dart';
import '../../data/repositories_impl/classes_repository_impl.dart';
import '../../domain/use_cases/watch_my_classes_usecase.dart';
import '../providers/my_classes_provider.dart';
import '../widgets/class_card.dart';
import '../widgets/empty_classes_view.dart';

class MyClassesPage extends StatelessWidget {
  const MyClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MyClassesProvider>(
      create: (_) => MyClassesProvider(
        watchMyClasses: WatchMyClassesUseCase(
          ClassesRepositoryImpl(ClassesRemoteDataSource()),
        ),
      ),
      child: const _MyClassesView(),
    );
  }
}

class _MyClassesView extends StatefulWidget {
  const _MyClassesView();

  @override
  State<_MyClassesView> createState() => _MyClassesViewState();
}

class _MyClassesViewState extends State<_MyClassesView> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.screenBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.createClass),
        backgroundColor: colors.primaryGreen,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          AppStrings.addClass,
          style: AppTextStyles.button.copyWith(color: colors.onPrimary),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.myClasses,
                        style: AppTextStyles.pageTitle.copyWith(
                          color: colors.primaryText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.manageYourClasses,
                        style: AppTextStyles.greeting.copyWith(
                          color: colors.secondaryText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ===== Search bar =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v.trim()),
                textInputAction: TextInputAction.search,
                style: TextStyle(color: colors.primaryText),
                decoration: InputDecoration(
                  hintText: 'Search classes',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: colors.secondaryText,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.secondaryText,
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: colors.secondaryText,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                            FocusScope.of(context).unfocus();
                          },
                        ),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colors.primaryGreen.withOpacity(0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colors.primaryGreen,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(child: _ClassesBody(query: _query)),
          ],
        ),
      ),
    );
  }
}

class _ClassesBody extends StatelessWidget {
  final String query;

  const _ClassesBody({required this.query});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Consumer<MyClassesProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return Center(
            child: CircularProgressIndicator(
              color: colors.primaryGreen,
            ),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.error!,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.checkInternetConnection,
                  style: AppTextStyles.footnote.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: provider.retry,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primaryGreen,
                  ),
                  child: const Text(AppStrings.retry),
                ),
              ],
            ),
          );
        }

        if (provider.classes.isEmpty) return const EmptyClassesView();

        final q = query.toLowerCase();
        final classes = q.isEmpty
            ? provider.classes
            : provider.classes
                .where((c) => c.name.toLowerCase().contains(q))
                .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العدد
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 20, 10),
              child: Text(
                '${classes.length} ${classes.length == 1 ? 'Class' : 'Classes'}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.secondaryText,
                ),
              ),
            ),

            Expanded(
              child: classes.isEmpty
                  ? Center(
                      child: Text(
                        'No classes found',
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.secondaryText,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: classes.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final item = classes[index];

                        return ClassCard(
                          key: ValueKey(item.id),
                          name: item.name,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.myClassesDetails,
                            arguments: item,
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}