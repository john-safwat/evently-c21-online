import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Event {
  final String? id;
  final String? uid;
  final String? creatorId;
  final String? title;
  final String? description;
  final DateTime? date;
  final TimeOfDay? timeOfDay;
  final String? category;
  final List<String> likes;

  Event({
    this.id,
    this.uid,
    this.creatorId,
    required this.title,
    required this.description,
    required this.date,
    required this.timeOfDay,
    required this.category,
    List<String>? likes,
  }) : likes = List.unmodifiable(likes ?? const <String>[]);

  bool canEdit(String? userId) =>
      userId != null &&
      userId.isNotEmpty &&
      id != null &&
      id!.isNotEmpty &&
      userId == (creatorId ?? uid);

  DateTime? get startsAt {
    final day = date;
    final time = timeOfDay;
    if (day == null || time == null) return null;
    return DateTime(day.year, day.month, day.day, time.hour, time.minute);
  }

  // Likes and ownership can change independently of the event form.
  Map<String, dynamic> get editableFields => {
    'title': title,
    'description': description,
    'dateTime': startsAt?.millisecondsSinceEpoch,
    'category': category,
  };

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'uid': uid,
    'creatorId': creatorId,
    'likes': likes,
    ...editableFields,
  };

  factory Event.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final document = snapshot.data()!;
    final timestamp = document['dateTime'];
    final date = switch (timestamp) {
      int ms => DateTime.fromMillisecondsSinceEpoch(ms),
      Timestamp value => value.toDate(),
      _ => null,
    };
    return Event(
      id: snapshot.id,
      uid: document['uid'],
      creatorId: document['creatorId'] ?? document['uid'],
      title: document['title'],
      description: document['description'],
      date: date,
      timeOfDay: date == null ? null : TimeOfDay.fromDateTime(date),
      category: document['category'],
      likes: (document['likes'] as List?)?.whereType<String>().toList(),
    );
  }
}
