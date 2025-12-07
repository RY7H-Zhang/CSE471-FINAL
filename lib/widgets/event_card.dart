import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/event.dart';
import '../services/firestore_service.dart';
import '../events/event_detail_page.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final _firestoreService = FirestoreService();

  EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final isInterested =
        uid != null && event.interestedUserIds.contains(uid);

    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        title: Text(event.title),
        subtitle: Text('${event.location} • ${event.category}'),
        trailing: IconButton(
          icon: Icon(
            isInterested ? Icons.star : Icons.star_border,
          ),
          onPressed: uid == null
              ? null
              : () {
            _firestoreService.toggleInterested(
              event.id,
              uid,
              !isInterested,
            );
          },
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => EventDetailPage(eventId: event.id),
            ),
          );
        },
      ),
    );
  }
}
