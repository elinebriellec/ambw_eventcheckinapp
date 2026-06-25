import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'services/seed_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (!kIsWeb) {
    await NotificationService.instance.initialize();
  }

  await SeedService.seedEvents().timeout(
    const Duration(seconds: 5),
    onTimeout: () => debugPrint('[Seed] Timeout, skip.'),
  );

  runApp(const EventCheckInApp());
}