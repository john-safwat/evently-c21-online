import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_c21_online/data/firebase/auth_service.dart';
import 'package:evently_c21_online/data/models/category_model.dart';
import 'package:evently_c21_online/data/models/event.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  static Future<void> addEvent(Event event) async {
    final collection = _getEventsCollection();
    final docRef = collection.doc();
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    event.id = docRef.id;
    event.uid = currentUid;
    event.creatorId = currentUid;
    await docRef.set(event);
  }

  static Future<List<Event>> getAllEvents() async {
    var snapshot = await _getEventsCollection().get();
    var data = snapshot.docs.map((event) => event.data()).toList();
    return data;
  }

  static Stream<QuerySnapshot<Event>> getAllEventStream(
    CategoryModel category,
  ) {
    if (category.id == "all") {
      return _getEventsCollection()
          .where(
            "dateTime",
            isGreaterThan: DateTime.now().millisecondsSinceEpoch,
          )
          .snapshots();
    }
    return _getEventsCollection()
        .where("category", isEqualTo: category.id)
        .snapshots();
  }

  static Future<void> updateEvent(Event event) async {
    await _getEventsCollection().doc(event.id).update(event.toFirestore());
  }

  static Future<void> deleteEvent(String eventId) async {
    await _getEventsCollection().doc(eventId).delete();
  }

  static Stream<DocumentSnapshot<Event>> getEventStream(String eventId) {
    return _getEventsCollection().doc(eventId).snapshots();
  }

  static Future<void> toggleEventLike(Event event) async {
    var uid = FirebaseAuth.instance.currentUser?.uid;
    if (event.likes.contains(uid)) {
      event.likes.remove(uid);
    } else {
      event.likes.add(uid ?? "");
    }
    await _getEventsCollection().doc(event.id).update(event.toFirestore());
  }

  static Stream<QuerySnapshot<Event>> getFavoriteEventStream(String query) {
    var uid = FirebaseAuth.instance.currentUser?.uid;
    return _getEventsCollection()
        .where("likes", arrayContains: uid)
        .snapshots();
  }
}
