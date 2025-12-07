import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime startTime;
  final DateTime endTime;
  final String host;
  final String? link;
  final List<String> tags;
  final List<String> majors;
  final List<String> interestedUserIds;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.startTime,
    required this.endTime,
    required this.host,
    this.link,
    required this.tags,
    required this.majors,
    required this.interestedUserIds,
  });

  factory Event.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Event(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      host: data['host'] ?? '',
      link: data['link'],
      tags: List<String>.from(data['tags'] ?? []),
      majors: List<String>.from(data['majors'] ?? []),
      interestedUserIds: List<String>.from(data['interestedUserIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'host': host,
      'link': link,
      'tags': tags,
      'majors': majors,
      'interestedUserIds': interestedUserIds,
    };
  }
}
