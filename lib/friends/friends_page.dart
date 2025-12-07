
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/firestore_service.dart';
import '../models/app_user.dart';
import '../models/event.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  final _firestoreService = FirestoreService();
  final _emailController = TextEditingController();
  bool _adding = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _showAddFriendDialog(AppUser me) async {
    _emailController.clear();
    String? errorText;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            Future<void> addFriend() async {
              final email = _emailController.text.trim();
              if (email.isEmpty) {
                setStateDialog(() {
                  errorText = 'Please enter an email.';
                });
                return;
              }

              setStateDialog(() {
                _adding = true;
                errorText = null;
              });

              try {
                final db = FirebaseFirestore.instance;

                // Find user with this email
                final snap = await db
                    .collection('users')
                    .where('email', isEqualTo: email)
                    .limit(1)
                    .get();

                if (snap.docs.isEmpty) {
                  setStateDialog(() {
                    errorText = 'No user found with that email.';
                    _adding = false;
                  });
                  return;
                }

                final friendDoc = snap.docs.first;
                final friendId = friendDoc.id;

                if (friendId == me.uid) {
                  setStateDialog(() {
                    errorText = 'You cannot add yourself.';
                    _adding = false;
                  });
                  return;
                }

                // Update my friends array
                await db.collection('users').doc(me.uid).update({
                  'friends': FieldValue.arrayUnion([friendId]),
                });

                if (context.mounted) Navigator.of(context).pop();
              } catch (e) {
                setStateDialog(() {
                  errorText = 'Error: $e';
                  _adding = false;
                });
              }
            }

            return AlertDialog(
              title: const Text('Add friend'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Friend\'s email',
                    ),
                  ),
                  if (errorText != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorText!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: _adding ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: _adding ? null : addFriend,
                  child: _adding
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    setState(() {
      _adding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<AppUser>(
      stream: _firestoreService.appUserStream(uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final me = snapshot.data!;

        return Column(
          children: [
            ListTile(
              title: const Text('Friends'),
              subtitle: Text('${me.friends.length} friends'),
              trailing: IconButton(
                icon: const Icon(Icons.person_add),
                onPressed: () => _showAddFriendDialog(me),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<AppUser>>(
                stream: _firestoreService.friendsStream(me.friends),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final friends = snap.data!;
                  if (friends.isEmpty) {
                    return const Center(
                      child: Text(
                        'No friends yet.\nTap the + icon to add a friend by email.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: friends.length,
                    itemBuilder: (context, index) {
                      final f = friends[index];
                      return ListTile(
                        title: Text(f.displayName.isEmpty
                            ? f.email
                            : f.displayName),
                        subtitle: Text(f.email),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FriendEventsPage(friend: f),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class FriendEventsPage extends StatelessWidget {
  final AppUser friend;
  const FriendEventsPage({super.key, required this.friend});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: Text('${friend.displayName}\'s events')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('events')
            .where('interestedUserIds', arrayContains: friend.uid)
            .orderBy('startTime')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No saved events.'));
          }
          final events = docs.map((doc) => Event.fromDoc(doc)).toList();
          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final e = events[index];
              return ListTile(
                title: Text(e.title),
                subtitle: Text(e.location),
              );
            },
          );
        },
      ),
    );
  }
}
