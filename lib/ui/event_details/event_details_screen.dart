import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/core/utils/dialog_utils.dart';
import 'package:evently_c21_online/data/firebase/events_firestore_service.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key});

  Future<void> _onDeletePressed(BuildContext context, Event event) async {
    await DialogUtils.showActionDialog(
      context,
      title: context.localizations.deleteEvent,
      message: context.localizations.deleteEventConfirmation,
      negativeActionTitle: context.localizations.cancel,
      postActionTitle: context.localizations.delete,
      barrierDismissible: true,
      postAction: () async {
        DialogUtils.showLoadingDialog(
          context,
          message: context.localizations.loading,
        );
        try {
          await EventsFirestoreService.deleteEvent(event.id!);
          if (!context.mounted) return;
          DialogUtils.hideDialog(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.localizations.eventDeletedSuccessfully),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } catch (e) {
          if (!context.mounted) return;
          DialogUtils.hideDialog(context);
          await DialogUtils.showActionDialog(
            context,
            title: context.localizations.error,
            message: e.toString(),
            postActionTitle: context.localizations.ok,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // the event is sent from the EventCard as a route argument
    final Event initialEvent =
        ModalRoute.of(context)!.settings.arguments as Event;

    // listen to the event so the screen updates after editing it
    return StreamBuilder<DocumentSnapshot<Event>>(
      stream: EventsFirestoreService.getEventStream(initialEvent.id!),
      builder: (context, snapshot) {
        final Event event = snapshot.data?.data() ?? initialEvent;
        final currentUid = FirebaseAuth.instance.currentUser?.uid;
        final bool isOwner =
            event.creatorId == null || event.creatorId == currentUid;

        return Scaffold(
          appBar: AppBar(
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.colors.outline),
                  ),
                  child: Icon(
                    Icons.chevron_left,
                    color: context.colors.primary,
                  ),
                ),
              ),
            ),
            title: Text(
              context.localizations.eventDetails,
              style: context.titleSmall?.copyWith(
                color: context.colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: isOwner
                ? [
                    IconButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.eventManagement,
                          arguments: event,
                        );
                      },
                      icon: Icon(
                        Icons.edit_outlined,
                        color: context.colors.primary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _onDeletePressed(context, event),
                      icon: Icon(
                        Icons.delete_outline,
                        color: context.colors.error,
                      ),
                    ),
                    8.horizontalSpacing,
                  ]
                : null,
          ),
          body: _EventDetailsBody(event: event),
        );
      },
    );
  }
}

class _EventDetailsBody extends StatelessWidget {
  final Event event;

  const _EventDetailsBody({required this.event});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppConfigProvider>(context);
    final category = CategoryModel.getById(event.category);
    final formattedDate = event.date != null
        ? DateFormat('dd MMMM', provider.locale).format(event.date!)
        : '';
    final formattedTime = event.timeOfDay?.format(context) ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Category image ----------
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              category.getImage(provider.isDark),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Center(
                child: Icon(
                  category.icon,
                  size: 48,
                  color: context.colors.primary,
                ),
              ),
            ),
          ),
          16.verticalSpacing,
          // ---------- Title ----------
          Text(
            event.title ?? '',
            style: context.titleSmall?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          16.verticalSpacing,
          // ---------- Date & time ----------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.outline),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.colors.outline),
                  ),
                  child: Icon(
                    Icons.calendar_month_outlined,
                    color: context.colors.primary,
                  ),
                ),
                12.horizontalSpacing,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formattedDate,
                      style: context.bodyLarge?.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    4.verticalSpacing,
                    Text(formattedTime, style: context.bodyMedium),
                  ],
                ),
              ],
            ),
          ),
          16.verticalSpacing,
          // ---------- Description ----------
          Text(
            context.localizations.description,
            style: context.bodyLarge?.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          8.verticalSpacing,
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.outline),
            ),
            child: Text(
              event.description ?? '',
              style: context.bodyMedium?.copyWith(
                color: context.colors.onSurface,
              ),
            ),
          ),
          16.verticalSpacing,
        ],
      ),
    );
  }
}
