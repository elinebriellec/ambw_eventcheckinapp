import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_item.dart';

class DataService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collection = 'events';

  static Future<List<EventItem>> events() async {
    final snapshot = await _db.collection(_collection).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return EventItem(
        id: doc.id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        date: (data['date'] is Timestamp)
            ? (data['date'] as Timestamp).toDate()
            : DateTime.fromMillisecondsSinceEpoch(data['date'] ?? 0),
        location: data['location'] ?? '',
        status: data['status'] ?? 'Open',
      );
    }).toList();
  }

  static Stream<List<EventItem>> watchEvents() {
    return _db.collection(_collection).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        return EventItem(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          date: (data['date'] is Timestamp)
              ? (data['date'] as Timestamp).toDate()
              : DateTime.fromMillisecondsSinceEpoch(data['date'] ?? 0),
          location: data['location'] ?? '',
          status: data['status'] ?? 'Open',
        );
      }).toList(),
    );
  }

  static Future<void> addEvent(EventItem event) {
    return _db.collection(_collection).add({
      'title': event.title,
      'description': event.description,
      'date': Timestamp.fromDate(event.date),
      'location': event.location,
      'status': event.status,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteEvent(String id) {
    return _db.collection(_collection).doc(id).delete();
  }
}