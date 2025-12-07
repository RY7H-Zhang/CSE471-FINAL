import 'package:flutter/material.dart';
import '../models/event_feedback.dart';

class CommentTile extends StatelessWidget {
  final EventFeedback feedback;
  const CommentTile({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text('${feedback.rating}★'),
      title: Text(feedback.comment.isEmpty ? '(No comment)' : feedback.comment),
      subtitle: Text(feedback.createdAt.toLocal().toString()),
    );
  }
}
