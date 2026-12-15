import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/data/firebase/events_firestore_service.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:evently_c21_online/ui/widgets/event_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FavoriteTab extends StatefulWidget {
  const FavoriteTab({super.key});

  @override
  State<FavoriteTab> createState() => _FavoriteTabState();
}

class _FavoriteTabState extends State<FavoriteTab> {
  final _favorites = EventsFirestoreService.getFavoriteEventStream();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (input) {
                setState(() => _query = input.trim().toLowerCase());
              },
              decoration: InputDecoration(
                hintText: context.localizations.searchFavorites,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Event>>(
              stream: _favorites,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(context.localizations.eventListFailed),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snapshot.data!.docs
                    .map((doc) => doc.data())
                    .where(
                      (e) => (e.title ?? '').toLowerCase().contains(_query),
                    )
                    .toList();
                if (data.isEmpty) {
                  return Center(
                    child: Text(context.localizations.noEventsFound),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemBuilder: (_, index) =>
                      EventCard(event: data[index], currentUid: currentUid),
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemCount: data.length,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
