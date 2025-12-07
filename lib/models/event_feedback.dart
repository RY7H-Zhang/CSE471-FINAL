import 'package:cloud_firestore/cloud_firestore.dart';

class EventFeedback {
  final String id;
  final String userId;
  final int rating;
  final String comment;
  final List<String> photoUrls;
  final DateTime createdAt;

  EventFeedback({
    required this.id,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.photoUrls,
    required this.createdAt,
  });

  factory EventFeedback.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventFeedback(
      id: doc.id,
      userId: data['userId'] ?? '',
      rating: data['rating'] ?? 0,
      comment: data['comment'] ?? '',
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'rating': rating,
      'comment': comment,
      'photoUrls': photoUrls,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
