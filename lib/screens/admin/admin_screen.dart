import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/event_item.dart';
import '../../services/data_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/app_button.dart';
import '../../core/utils/formatters.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List<AppUser> users = [
    const AppUser(id: 'u1', name: 'Livia Gabrielle', email: 'admin@kampus.ac.id', role: 'admin', isActive: true),
    const AppUser(id: 'u2', name: 'Student A', email: 'student@kampus.ac.id', role: 'user', isActive: true),
    const AppUser(id: 'u3', name: 'Student B', email: 'b@campus.ac.id', role: 'user', isActive: false),
  ];

  late Future<List<EventItem>> eventsFuture;

  final _titleC = TextEditingController();
  final _descC  = TextEditingController();
  final _locC   = TextEditingController();
  String _statusVal = 'Open';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));

  @override
  void initState() {
    super.initState();
    eventsFuture = DataService.events();
  }

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    _locC.dispose();
    super.dispose();
  }

  void _refresh() => setState(() { eventsFuture = DataService.events(); });

  Future<void> _pickDate(StateSetter setLocal) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      // Tambah time picker juga
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      setLocal(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          pickedTime?.hour ?? _selectedDate.hour,
          pickedTime?.minute ?? _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _showAddEventDialog() async {
    _titleC.clear();
    _descC.clear();
    _locC.clear();
    _statusVal = 'Open';
    _selectedDate = DateTime.now().add(const Duration(days: 3));

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tambah Event'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                controller: _titleC,
                decoration: const InputDecoration(
                    labelText: 'Judul', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descC,
                decoration: const InputDecoration(
                    labelText: 'Deskripsi', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _locC,
                decoration: const InputDecoration(
                    labelText: 'Lokasi', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),

              // ── Date & Time Picker ──────────────────────
              InkWell(
                onTap: () => _pickDate(setLocal),
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal & Waktu',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(Formatters.dateTime(_selectedDate)),
                ),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _statusVal,
                decoration: const InputDecoration(
                    labelText: 'Status', border: OutlineInputBorder()),
                items: ['Open', 'Scheduled', 'Reminder']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setLocal(() => _statusVal = v!),
              ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (_titleC.text.isEmpty) return;
                Navigator.pop(ctx);
                await DataService.addEvent(EventItem(
                  id: '',
                  title: _titleC.text,
                  description: _descC.text,
                  date: _selectedDate,
                  location: _locC.text.isEmpty ? 'Online' : _locC.text,
                  status: _statusVal,
                ));
                NotificationService.instance.addNotification(
                    'Event baru dibuat', 'Admin menambahkan "${_titleC.text}".');
                _refresh();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleUserStatus(int index) {
    setState(() {
      users[index] = users[index].copyWith(isActive: !users[index].isActive);
    });
    NotificationService.instance.addNotification(
      'Status user berubah',
      '${users[index].name} sekarang ${users[index].isActive ? "aktif" : "nonaktif"}.',
    );
  }

  Future<void> _deleteEvent(String id, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Event?'),
        content: Text('Event "$title" akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await DataService.deleteEvent(id);
    NotificationService.instance
        .addNotification('Event dihapus', '"$title" telah dihapus.');
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: FutureBuilder<List<EventItem>>(
        future: eventsFuture,
        builder: (context, snapshot) {
          final events = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Kelola Event',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              AppButton(
                  text: '+ Tambah Event Baru', onPressed: _showAddEventDialog),
              const SizedBox(height: 12),

              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator()),

              ...events.map((event) => Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: event.status == 'Open'
                            ? Colors.green.shade100
                            : Colors.orange.shade100,
                        child: Icon(Icons.event,
                            color: event.status == 'Open'
                                ? Colors.green
                                : Colors.orange),
                      ),
                      title: Text(event.title,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          '${event.location} • ${event.status}\n${Formatters.dateTime(event.date)}'),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        onPressed: () => _deleteEvent(event.id, event.title),
                      ),
                    ),
                  )),

              const SizedBox(height: 24),
              const Text('Kelola User & Role',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Toggle aktif/nonaktif dan lihat role tiap user.',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 12),

              ...users.asMap().entries.map((entry) {
                final index = entry.key;
                final user = entry.value;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: user.role == 'admin'
                          ? Colors.indigo.shade100
                          : Colors.grey.shade200,
                      child: Icon(
                        user.role == 'admin'
                            ? Icons.admin_panel_settings
                            : Icons.person,
                        color: user.role == 'admin'
                            ? Colors.indigo
                            : Colors.grey,
                      ),
                    ),
                    title: Text(user.name,
                        style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle:
                        Text('${user.email}\nRole: ${user.role}'),
                    isThreeLine: true,
                    trailing: Switch(
                      value: user.isActive,
                      onChanged: (_) => _toggleUserStatus(index),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}