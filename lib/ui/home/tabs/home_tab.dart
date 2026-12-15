import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/data/firebase/events_firestore_service.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:evently_c21_online/ui/widgets/categories_tab_bar.dart';
import 'package:evently_c21_online/ui/widgets/event_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  CategoryModel _selectedCategory = CategoryModel.allCategory;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppConfigProvider>(context);
    final user = FirebaseAuth.instance.currentUser;
    final displayName =
        (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : (user?.email?.split('@').first ?? 'Guest');

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${context.localizations.welcomeBack} ✨',
                        style: context.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      4.verticalSpacing,
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.titleSmall?.copyWith(
                          color: context.colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    provider.changeTheme(
                      provider.isDark ? ThemeMode.light : ThemeMode.dark,
                    );
                  },
                  icon: Icon(
                    provider.isDark
                        ? Icons.nightlight_round_outlined
                        : Icons.wb_sunny_outlined,
                    color: context.colors.primary,
                    size: 26,
                  ),
                ),
                4.horizontalSpacing,
                InkWell(
                  onTap: () {
                    provider.changeLanguage(provider.isEnglish ? 'ar' : 'en');
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      provider.isEnglish ? 'EN' : 'AR',
                      style: context.bodyMedium?.copyWith(
                        color: context.colors.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          16.verticalSpacing,
          CategoriesTabBar(
            categories: CategoryModel.homeCategories,
            selectedCategory: _selectedCategory,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onCategorySelected: (category) {
              setState(() {
                _selectedCategory = category;
              });
            },
          ),
          16.verticalSpacing,
          Expanded(
            child: StreamBuilder<QuerySnapshot<Event>>(
              stream: EventsFirestoreService.getAllEventStream(
                _selectedCategory,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == .waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(context.localizations.eventListFailed),
                  );
                } else {
                  var data =
                      snapshot.data?.docs.map((e) => e.data()).toList() ?? [];
                  if (data.isEmpty) {
                    return Center(
                      child: Text(context.localizations.noEventsFound),
                    );
                  } else {
                    return ListView.separated(
                      padding: EdgeInsets.all(16),
                      itemBuilder: (_, index) =>
                          EventCard(event: data[index], currentUid: user?.uid),
                      separatorBuilder: (_, _) => SizedBox(height: 16),
                      itemCount: data.length,
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
