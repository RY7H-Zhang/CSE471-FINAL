
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'auth_gate.dart';  

 
const FirebaseOptions firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyBMOTMa8ZC2xfXauWxPJQc1B0Vl7KizZ_w',
  appId: '1:404263561436:android:6816e93b8c99559a39ec19',               
  messagingSenderId: '404263561436',   
  projectId: 'app1-55d9e', 
  storageBucket: 'app1-55d9e.firebasestorage.app',        
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const CampusEventsApp());
}

class CampusEventsApp extends StatelessWidget {
  const CampusEventsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Events',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const AuthGate(),
    );
  }
}
