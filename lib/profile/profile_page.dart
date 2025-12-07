 
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';  

import '../services/firestore_service.dart';
import '../services/recommendation_service.dart';
import '../models/app_user.dart';
import '../models/event.dart';
import '../widgets/event_card.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _firestoreService = FirestoreService();
  final _recoService = RecommendationService();

  final _majorController = TextEditingController();
  final _hobbyController = TextEditingController();
  List<String> _hobbies = [];
  bool _isPublic = true;

  @override
  void dispose() {
    _majorController.dispose();
    _hobbyController.dispose();
    super.dispose();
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
        final user = snapshot.data!;

    
        _majorController.text = user.major;
        _hobbies = List<String>.from(user.hobbies);
        _isPublic = user.isProfilePublic;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
              TextFormField(
                controller: _majorController,
                decoration: const InputDecoration(labelText: 'Major'),
                onChanged: (_) => _saveProfile(user),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _hobbies
                    .map(
                      (h) => Chip(
                        label: Text(h),
                        onDeleted: () {
                          setState(() {
                            _hobbies.remove(h);
                          });
                          _saveProfile(user);
                        },
                      ),
                    )
                    .toList(),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _hobbyController,
                      decoration:
                          const InputDecoration(labelText: 'Add hobby'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      final h = _hobbyController.text.trim();
                      if (h.isEmpty) return;
                      setState(() {
                        _hobbies.add(h.toLowerCase());
                        _hobbyController.clear();
                      });
                      _saveProfile(user);
                    },
                  ),
                ],
              ),
              SwitchListTile(
                title: const Text('Make profile public'),
                value: _isPublic,
                onChanged: (v) {
                  setState(() => _isPublic = v);
                  _saveProfile(user);
                },
              ),
              const Divider(),
              Text(
                'Recommended events',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _RecommendedEventsSection(
                user: user,
                recoService: _recoService,
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveProfile(AppUser oldUser) async {
    final user = AppUser(
      uid: oldUser.uid,
      displayName: oldUser.displayName,
      email: oldUser.email,
      major: _majorController.text.trim(),
      hobbies: _hobbies,
      isProfilePublic: _isPublic,
      friends: oldUser.friends,
    );
    await _firestoreService.updateUserProfile(user);
  }
}

class _RecommendedEventsSection extends StatelessWidget {
  final AppUser user;
  final RecommendationService recoService;

  const _RecommendedEventsSection({
    required this.user,
    required this.recoService,
  });

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    final now = DateTime.now();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db
          .collection('events')
          .where(
            'startTime',
            isGreaterThanOrEqualTo: Timestamp.fromDate(now),
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        var events = docs.map((d) => Event.fromDoc(d)).toList();
        events = recoService.rankEvents(user, events);

        if (events.isEmpty) {
          return const Text('No recommended events yet. Try adding hobbies.');
        }

        return Column(
          children: events.map((e) => EventCard(event: e)).toList(),
        );
      },
    );
  }
}
