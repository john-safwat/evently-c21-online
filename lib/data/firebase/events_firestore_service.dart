import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum EventSaveError implements Exception {
  signedOut,
  notOwner,
  missing,
  changed,
  past,
}

class EventsFirestoreService {
  static const String _collectionName = 'events';

  static CollectionReference<Event> _getEventsCollection() {
    return FirebaseFirestore.instance
        .collection(_collectionName)
        .withConverter<Event>(
          fromFirestore: Event.fromFirestore,
          toFirestore: (event, _) => event.toFirestore(),
        );
  }

  static String get _userId {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw EventSaveError.signedOut;
    return uid;
  }

  static Future<void> addEvent(Event event) async {
    final uid = _userId;
    final ref = _getEventsCollection().doc();
    await ref.set(
      Event(
        id: ref.id,
        uid: uid,
        creatorId: uid,
        title: event.title,
        description: event.description,
        date: event.date,
        timeOfDay: event.timeOfDay,
        category: event.category,
      ),
    );
  }

  static Future<void> updateEvent(Event original, Event edited) async {
    final uid = _userId;
    if (!original.canEdit(uid) || edited.id != original.id) {
      throw EventSaveError.notOwner;
    }
    final db = FirebaseFirestore.instance;
    final ref = db.collection(_collectionName).doc(original.id!);
    await db.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) throw EventSaveError.missing;
      final latest = Event.fromFirestore(snapshot, null);
      if (!latest.canEdit(uid)) throw EventSaveError.notOwner;
      if (!mapEquals(latest.editableFields, original.editableFields)) {
        throw EventSaveError.changed;
      }
      if (edited.startsAt?.isAfter(DateTime.now()) != true) {
        throw EventSaveError.past;
      }
      transaction.update(ref, edited.editableFields);
    });
  }

  static Future<List<Event>> getAllEvents() async {
    final snapshot = await _getEventsCollection().get();
    return snapshot.docs.map((event) => event.data()).toList();
  }

  static Stream<QuerySnapshot<Event>> getAllEventStream(
    CategoryModel category,
  ) {
    if (category.id == 'all') {
      return _getEventsCollection()
          .where(
            'dateTime',
            isGreaterThan: DateTime.now().millisecondsSinceEpoch,
          )
          .snapshots();
    }
    return _getEventsCollection()
        .where('category', isEqualTo: category.id)
        .snapshots();
  }

  static Future<void> toggleEventLike(Event event) async {
    final uid = _userId;
    if (event.id == null || event.id!.isEmpty) throw EventSaveError.missing;
    await _getEventsCollection().doc(event.id!).update({
      'likes': event.likes.contains(uid)
          ? FieldValue.arrayRemove([uid])
          : FieldValue.arrayUnion([uid]),
    });
  }

  static Stream<QuerySnapshot<Event>> getFavoriteEventStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.error(EventSaveError.signedOut);
    return _getEventsCollection()
        .where('likes', arrayContains: uid)
        .snapshots();
  }
}
