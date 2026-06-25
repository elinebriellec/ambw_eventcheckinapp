import 'package:flutter/material.dart';
import '../core/utils/formatters.dart';
import '../models/event_item.dart';
import 'status_chip.dart';

class EventTile extends StatelessWidget {
  final EventItem event;
  final VoidCallback onTap;

  const EventTile({
    super.key,
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        leading: const CircleAvatar(
          child: Icon(Icons.event),
        ),
        title: Text(
          event.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.description, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Text('${event.location} • ${Formatters.date(event.date)}'),
            ],
          ),
        ),
        trailing: StatusChip(text: event.status),
      ),
    );
  }
}