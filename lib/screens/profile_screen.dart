import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(height: 20),

          // ── Profile Image ──────────────────
          CircleAvatar(
            radius: 60,
            backgroundColor: Colors.deepPurple.shade100,
            backgroundImage: auth.profileImageUrl.isNotEmpty
                ? NetworkImage(auth.profileImageUrl)
                : null,
            child: auth.profileImageUrl.isEmpty
                ? Icon(Icons.person, size: 60, color: Colors.deepPurple)
                : null,
          ),
          SizedBox(height: 16),

          // ── Name ──────────────────────────
          Text(
            auth.user?['name'] ?? '',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),

          // ── Email ─────────────────────────
          Text(
            auth.user?['email'] ?? '',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          SizedBox(height: 30),

          // ── Info Cards ────────────────────
          _InfoCard(
            icon: Icons.person,
            title: 'Full Name',
            value: auth.user?['name'] ?? '',
          ),
          _InfoCard(
            icon: Icons.email,
            title: 'Email',
            value: auth.user?['email'] ?? '',
          ),
          _InfoCard(
            icon: Icons.key,
            title: 'User ID',
            value: '#${auth.user?['id']}',
          ),

          SizedBox(height: 30),

          // ── Logout Button ─────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => auth.logout(),
              icon: Icon(Icons.logout),
              label: Text('Logout', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.deepPurple.shade50,
          child: Icon(icon, color: Colors.deepPurple),
        ),
        title: Text(title, style: TextStyle(color: Colors.grey, fontSize: 12)),
        subtitle: Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
