import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/data_service.dart';
import '../../services/auth_service.dart';
import '../../services/theme_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/event_tile.dart';
import '../detail/event_detail_screen.dart';
import '../admin/admin_screen.dart';
import '../profile/profile_screen.dart';
import '../qr/qr_screen.dart';
import '../upload/upload_screen.dart';
import '../map/map_screen.dart';
import '../notification/notification_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.role == 'admin';
    final notifService = NotificationService.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          AnimatedBuilder(
            animation: notifService,
            builder: (context, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none),
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const NotificationScreen())),
                  ),
                  if (notifService.unreadCount > 0)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${notifService.unreadCount}',
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: DataService.watchEvents(), // pakai Stream biar realtime
        builder: (context, snapshot) {
          final events = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Dark mode toggle
              Consumer<ThemeService>(
                builder: (context, theme, _) {
                  final dark = theme.themeMode == ThemeMode.dark;
                  return AppCard(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Dark Mode'),
                      subtitle: const Text('Ubah tampilan aplikasi'),
                      value: dark,
                      onChanged: theme.toggle,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Upcoming Events',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              if (events.isEmpty && snapshot.connectionState != ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('Belum ada event.')),
                ),

              ...events.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EventTile(
                      event: e,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => EventDetailScreen(event: e)),
                      ),
                    ),
                  )),

              const SizedBox(height: 16),

              // Action buttons
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const UploadScreen())),
                    icon: const Icon(Icons.upload),
                    label: const Text('Upload'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const QrScreen())),
                    icon: const Icon(Icons.qr_code),
                    label: const Text('QR'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MapScreen())),
                    icon: const Icon(Icons.map),
                    label: const Text('Peta'),
                  ),
                  if (isAdmin)
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const AdminScreen())),
                      icon: const Icon(Icons.admin_panel_settings),
                      label: const Text('Admin'),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}