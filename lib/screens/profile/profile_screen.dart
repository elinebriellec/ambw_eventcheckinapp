import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final email = user?.email ?? 'student@kampus.ac.id';
    final role = AuthService.role;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(radius: 34, child: Icon(Icons.person, size: 34)),
            const SizedBox(height: 16),
            Text('Nama: ${user?.displayName ?? 'Student'}', style: const TextStyle(fontSize: 18)),
            Text('Email: $email'),
            Text('Role: $role'),
            const Spacer(),
            AppButton(
              text: 'Logout',
              onPressed: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }
}