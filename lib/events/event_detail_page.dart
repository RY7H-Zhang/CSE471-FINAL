import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/event.dart';
import '../models/event_feedback.dart';
import '../services/firestore_service.dart';
import '../widgets/rating_stars.dart';
import '../widgets/comment_tile.dart';

class EventDetailPage extends StatelessWidget {
  final String eventId;
  EventDetailPage({super.key, required this.eventId});

  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Event details')),
      body: StreamBuilder<Event>(
        stream: _firestoreService.eventStream(eventId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final event = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                title: Text(event.title),
                subtitle: Text('${event.location} • ${event.host}'),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(event.description),
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<List<EventFeedback>>(
                  stream: _firestoreService.feedbackStream(eventId),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final feedbacks = snapshot.data!;
                    if (feedbacks.isEmpty) {
                      return const Center(
                          child: Text('No ratings yet. Be the first!'));
                    }
                    return ListView.builder(
                      itemCount: feedbacks.length,
                      itemBuilder: (context, index) {
                        return CommentTile(feedback: feedbacks[index]);
                      },
                    );
                  },
                ),
              ),
              if (uid != null)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Rate & comment'),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => _FeedbackSheet(eventId: eventId),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FeedbackSheet extends StatefulWidget {
  final String eventId;
  const _FeedbackSheet({required this.eventId});

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  int _rating = 3;
  final _controller = TextEditingController();
  bool _submitting = false;
  final _firestoreService = FirestoreService();

  Future<void> _submit() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    setState(() => _submitting = true);
    final feedback = EventFeedback(
      id: uid,  
      userId: uid,
      rating: _rating,
      comment: _controller.text.trim(),
      photoUrls: const [],  
      createdAt: DateTime.now(),
    );
    await _firestoreService.submitFeedback(
      eventId: widget.eventId,
      feedback: feedback,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('How was the event?'),
            const SizedBox(height: 8),
            RatingStars(
              rating: _rating,
              onChanged: (value) => setState(() => _rating = value),
            ),
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Comment (optional)',
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const CircularProgressIndicator()
                  : const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
