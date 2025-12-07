import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/event.dart';
import '../models/event_feedback.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // Users
  Future<void> updateUserProfile(AppUser user) {
    return _db.collection('users').doc(user.uid).update(user.toMap());
  }

  Stream<AppUser> appUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(AppUser.fromDoc);
  }

  Stream<List<AppUser>> friendsStream(List<String> friendIds) {
    if (friendIds.isEmpty) {
      return Stream.value([]);
    }
    return _db
        .collection('users')
        .where(FieldPath.documentId, whereIn: friendIds)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(AppUser.fromDoc).toList());
  }

// Events
 Stream<List<Event>> eventsInRange(DateTime start, DateTime end) {
   return _db
       .collection('events')
       .where(
         'startTime',
         isGreaterThanOrEqualTo: Timestamp.fromDate(start),
       )
       .orderBy('startTime')
       .snapshots()
       .map((snapshot) {
         final events = snapshot.docs.map(Event.fromDoc).toList();
         // Filter out events that start after "end" in Dart
         return events.where((e) => e.startTime.isBefore(end)).toList();
       });
 }


  Stream<Event> eventStream(String eventId) {
    return _db.collection('events').doc(eventId).snapshots().map(Event.fromDoc);
  }

  Future<void> toggleInterested(String eventId, String uid, bool interested) {
    final ref = _db.collection('events').doc(eventId);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() as Map<String, dynamic>;
      final list = List<String>.from(data['interestedUserIds'] ?? []);
      if (interested) {
        if (!list.contains(uid)) list.add(uid);
      } else {
        list.remove(uid);
      }
      tx.update(ref, {'interestedUserIds': list});
    });
  }

  // Feedback
  Stream<List<EventFeedback>> feedbackStream(String eventId) {
    return _db
        .collection('events')
        .doc(eventId)
        .collection('feedback')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(EventFeedback.fromDoc).toList());
  }

  Future<void> submitFeedback({
    required String eventId,
    required EventFeedback feedback,
  }) {
    final ref = _db
        .collection('events')
        .doc(eventId)
        .collection('feedback')
        .doc(feedback.id);
    return ref.set(feedback.toMap());
  }
}
