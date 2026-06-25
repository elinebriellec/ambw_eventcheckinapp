import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_item.dart';
import 'data_service.dart';

class SeedService {
  static Future<void> seedEvents() async {
    final existing = await FirebaseFirestore.instance.collection('events').get();
    if (existing.docs.isNotEmpty) return;

    final items = [
      EventItem(
        id: '',
        title: 'Seminar Teknologi',
        description: 'Seminar tentang AI, Cloud, dan product design.',
        date: DateTime.now().add(const Duration(days: 2)),
        location: 'Aula Kampus',
        status: 'Open',
      ),
      EventItem(
        id: '',
        title: 'Workshop Flutter',
        description: 'Belajar Flutter dari nol sampai jadi app.',
        date: DateTime.now().add(const Duration(days: 5)),
        location: 'Lab Komputer 2',
        status: 'Open',
      ),
      EventItem(
        id: '',
        title: 'Hackathon Kampus',
        description: 'Kompetisi membangun aplikasi dalam 24 jam.',
        date: DateTime.now().add(const Duration(days: 10)),
        location: 'Gedung Serbaguna',
        status: 'Open',
      ),
    ];

    for (final item in items) {
      await DataService.addEvent(item);
    }
  }
}