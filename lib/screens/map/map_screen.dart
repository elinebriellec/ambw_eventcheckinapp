import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/event_item.dart';
import '../../services/data_service.dart';
import '../../widgets/status_chip.dart';
import '../detail/event_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  static const LatLng _defaultCenter = LatLng(-7.2575, 112.7521);
  static const double _defaultZoom = 14.5;

  EventItem? _selectedEvent;
  String _filterStatus = 'All';

  // Fallback coords — distribusi sekitar kampus
  // Kalau event punya field 'lat'/'lng' di Firestore, bisa diganti dengan data asli
  final List<LatLng> _spreadCoords = const [
    LatLng(-7.2560, 112.7510),
    LatLng(-7.2590, 112.7535),
    LatLng(-7.2545, 112.7498),
    LatLng(-7.2610, 112.7520),
    LatLng(-7.2570, 112.7560),
  ];

  LatLng _coordForIndex(int index) =>
      _spreadCoords[index % _spreadCoords.length];

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':      return Colors.green;
      case 'scheduled': return Colors.orange;
      case 'reminder':  return Colors.blue;
      default:          return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'open':      return Icons.event_available;
      case 'scheduled': return Icons.schedule;
      case 'reminder':  return Icons.alarm;
      default:          return Icons.event;
    }
  }

  void _focusEvent(EventItem event, int index) {
    final coord = _coordForIndex(index);
    setState(() => _selectedEvent = event);
    _mapController.move(LatLng(coord.latitude - 0.002, coord.longitude), 16);
    _showBottomSheet(event);
  }

  void _showBottomSheet(EventItem event) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EventBottomSheet(
        event: event,
        onDetail: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokasi Event'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Reset view',
            onPressed: () {
              _mapController.move(_defaultCenter, _defaultZoom);
              setState(() => _selectedEvent = null);
            },
          ),
        ],
      ),
      body: StreamBuilder<List<EventItem>>(
        stream: DataService.watchEvents(),
        builder: (context, snapshot) {
          final allEvents = snapshot.data ?? [];
          final events = _filterStatus == 'All'
              ? allEvents
              : allEvents.where((e) => e.status == _filterStatus).toList();

          return Stack(
            children: [
              // ── MAP ──────────────────────────────────────
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _defaultCenter,
                  initialZoom: _defaultZoom,
                  minZoom: 10,
                  maxZoom: 18,
                  onTap: (_, __) => setState(() => _selectedEvent = null),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.event_checkin_app',
                    maxNativeZoom: 19,
                  ),
                  MarkerLayer(
                    markers: events.asMap().entries.map((entry) {
                      final index = entry.key;
                      final event = entry.value;
                      final coord = _coordForIndex(index);
                      final isSelected = _selectedEvent?.id == event.id;

                      return Marker(
                        point: coord,
                        width: isSelected ? 58 : 46,
                        height: isSelected ? 58 : 46,
                        child: GestureDetector(
                          onTap: () => _focusEvent(event, index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: _statusColor(event.status),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: isSelected ? 3 : 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _statusColor(event.status)
                                      .withValues(alpha: 0.45),
                                  blurRadius: isSelected ? 14 : 6,
                                  spreadRadius: isSelected ? 2 : 0,
                                ),
                              ],
                            ),
                            child: Icon(
                              _statusIcon(event.status),
                              color: Colors.white,
                              size: isSelected ? 28 : 22,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),

              // ── FILTER CHIPS ──────────────────────────────
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Open', 'Scheduled', 'Reminder']
                        .map((s) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(s),
                                selected: _filterStatus == s,
                                onSelected: (_) =>
                                    setState(() => _filterStatus = s),
                                backgroundColor:
                                    Theme.of(context).colorScheme.surface,
                                selectedColor: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),

              // ── EVENT COUNT BADGE ─────────────────────────
              Positioned(
                bottom: 24,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.place,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        '${events.length} event ditampilkan',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),

              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
class _EventBottomSheet extends StatelessWidget {
  final EventItem event;
  final VoidCallback onDetail;

  const _EventBottomSheet({required this.event, required this.onDetail});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  event.title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              StatusChip(text: event.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.location_on, size: 15, color: Colors.grey),
            const SizedBox(width: 6),
            Text(event.location,
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.calendar_today, size: 15, color: Colors.grey),
            const SizedBox(width: 6),
            Text(
              '${event.date.day}/${event.date.month}/${event.date.year}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ]),
          const SizedBox(height: 10),
          Text(event.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onDetail,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Lihat Detail Event'),
            ),
          ),
        ],
      ),
    );
  }
}