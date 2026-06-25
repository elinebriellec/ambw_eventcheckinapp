import 'package:flutter/material.dart';
import '../../core/utils/formatters.dart';
import '../../services/notification_service.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = NotificationService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          IconButton(
            onPressed: service.markAllAsRead,
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
          ),
          IconButton(
            onPressed: service.clearAll,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear all',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: service,
        builder: (context, _) {
          if (service.items.isEmpty) {
            return const Center(child: Text('Belum ada notifikasi'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: service.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = service.items[index];
              return Card(
                child: ListTile(
                  onTap: () => service.markAsRead(item.id),
                  leading: CircleAvatar(
                    child: Icon(
                      item.isRead ? Icons.notifications_none : Icons.notifications_active,
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontWeight: item.isRead ? FontWeight.w400 : FontWeight.bold,
                    ),
                  ),
                  subtitle: Text('${item.body}\n${Formatters.dateTime(item.createdAt)}'),
                  isThreeLine: true,
                  trailing: item.isRead
                      ? const Icon(Icons.done, size: 18)
                      : const Icon(Icons.fiber_new, size: 18),
                ),
              );
            },
          );
        },
      ),
    );
  }
}