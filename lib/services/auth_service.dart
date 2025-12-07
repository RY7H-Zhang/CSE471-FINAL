import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _usersRef = FirebaseFirestore.instance.collection('users');

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<AppUser?> getCurrentAppUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _usersRef.doc(user.uid).get();
    if (!doc.exists) return null;
    return AppUser.fromDoc(doc);
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );


    try {
      await _usersRef.doc(cred.user!.uid).set({
        'displayName': displayName,
        'email': email,
        'major': '',
        'hobbies': [],
        'isProfilePublic': true,
        'friends': [],
      });
    } catch (e, st) {

      print('Error creating user profile doc: $e');
      print(st);
    }

    return cred;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();
}
