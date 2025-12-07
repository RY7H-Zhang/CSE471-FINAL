import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final String major;
  final List<String> hobbies;
  final bool isProfilePublic;
  final List<String> friends;

  AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.major,
    required this.hobbies,
    required this.isProfilePublic,
    required this.friends,
  });

  factory AppUser.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      displayName: data['displayName'] ?? '',
      email: data['email'] ?? '',
      major: data['major'] ?? '',
      hobbies: List<String>.from(data['hobbies'] ?? []),
      isProfilePublic: data['isProfilePublic'] ?? true,
      friends: List<String>.from(data['friends'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'major': major,
      'hobbies': hobbies,
      'isProfilePublic': isProfilePublic,
      'friends': friends,
    };
  }
}
