import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'firebase_options.dart';
import 'app/app.dart';
import 'features/auth/data/models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Adapters if any (would need to generate them)
  // For now, using simple boxes or JSON storage
  
  // Open Hive boxes
  await Hive.openBox('settings');
  await Hive.openBox('user_box');
  await Hive.openBox('history_box');
  await Hive.openBox('profile_box');
  // In a real app, UserModel would have a generated adapter
  // Hive.registerAdapter(UserModelAdapter());
  // await Hive.openBox<UserModel>('user_box');

  runApp(const MedRagApp());
}
