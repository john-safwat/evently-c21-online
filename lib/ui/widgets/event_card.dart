import 'dart:math';

import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/data/firebase/events_firestore_service.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;

  const EventCard({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppConfigProvider>(context);
    final category = CategoryModel.getById(event.category);
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final isFavorite = currentUid != null && event.likes.contains(currentUid);
    final formattedDate = event.date != null
        ? DateFormat('dd MMM', provider.locale).format(event.date!)
        : '';

    return InkWell(
      onTap:
          onTap ??
          () => Navigator.pushNamed(
            context,
            AppRoutes.eventDetails,
            arguments: event,
          ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.outline, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                category.getImage(provider.isDark),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        category.icon,
                        size: 48,
                        color: context.colors.primary,
                      ),
                      8.verticalSpacing,
                      Text(
                        category.getLocalizedName(context),
                        style: context.titleMedium?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (formattedDate.isNotEmpty)
              PositionedDirectional(
                top: 10,
                start: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: context.colors.outline, width: 1),
                  ),
                  child: Text(
                    formattedDate,
                    style: context.bodyMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: context.colors.outline, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        event.title ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.bodyMedium?.copyWith(
                          color: context.colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    8.horizontalSpacing,
                    InkWell(
                      onTap: () {
                        EventsFirestoreService.toggleEventLike(event);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: context.colors.primary,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
