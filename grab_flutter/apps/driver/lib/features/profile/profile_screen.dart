import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // TODO: Navigate to settings
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 24),
            _buildStatsCard(context),
            const SizedBox(height: 16),
            _buildDocumentStatus(context),
            const SizedBox(height: 16),
            _buildMenuSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFF00B14F).withAlpha(50),
                  child: const Text(
                    'A',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00B14F),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFF00B14F),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Ahmad Razak',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                const Text(
                  '4.85',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00B14F).withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Gold Driver',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF00B14F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Driver since Jan 2023',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatItem('2,450', 'Total Trips'),
            Container(width: 1, height: 40, color: Colors.grey.shade700),
            _buildStatItem('4.85', 'Rating'),
            Container(width: 1, height: 40, color: Colors.grey.shade700),
            _buildStatItem('92%', 'Acceptance'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00B14F),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade400,
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentStatus(BuildContext context) {
    final documents = [
      _DocumentStatus(
        title: 'Driving License',
        status: _DocStatus.approved,
        expiry: 'Expires Dec 2025',
      ),
      _DocumentStatus(
        title: 'Vehicle Registration',
        status: _DocStatus.approved,
        expiry: 'Expires Mar 2026',
      ),
      _DocumentStatus(
        title: 'Insurance',
        status: _DocStatus.expiring,
        expiry: 'Expires Aug 2026',
      ),
      _DocumentStatus(
        title: 'Background Check',
        status: _DocStatus.approved,
        expiry: 'Verified',
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Documents',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () => context.push('/document-upload'),
                  child: const Text('Manage'),
                ),
              ],
            ),
            ...documents.map(
              (doc) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      doc.status == _DocStatus.approved
                          ? Icons.check_circle
                          : doc.status == _DocStatus.expiring
                              ? Icons.warning
                              : Icons.pending,
                      size: 18,
                      color: doc.status == _DocStatus.approved
                          ? const Color(0xFF00B14F)
                          : doc.status == _DocStatus.expiring
                              ? Colors.orange
                              : Colors.grey,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            doc.expiry,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final menuItems = [
      _MenuItem(
        icon: Icons.directions_car_outlined,
        title: 'Vehicle Management',
        onTap: () => context.push('/vehicle-management'),
      ),
      _MenuItem(
        icon: Icons.description_outlined,
        title: 'Upload Documents',
        onTap: () => context.push('/document-upload'),
      ),
      _MenuItem(
        icon: Icons.notifications_outlined,
        title: 'Notification Settings',
        onTap: () {
          // TODO: Navigate to notification settings
        },
      ),
      _MenuItem(
        icon: Icons.payment_outlined,
        title: 'Payout Settings',
        onTap: () {
          // TODO: Navigate to payout settings
        },
      ),
      _MenuItem(
        icon: Icons.help_outline,
        title: 'Help & Support',
        onTap: () {
          // TODO: Navigate to help & support
        },
      ),
      _MenuItem(
        icon: Icons.description_outlined,
        title: 'Terms & Conditions',
        onTap: () {
          // TODO: Navigate to T&C
        },
      ),
      _MenuItem(
        icon: Icons.logout,
        title: 'Sign Out',
        onTap: () => context.go('/login'),
        isDestructive: true,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: menuItems.map((item) {
            return ListTile(
              leading: Icon(
                item.icon,
                color: item.isDestructive
                    ? const Color(0xFFFF4444)
                    : Colors.grey.shade300,
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  color: item.isDestructive
                      ? const Color(0xFFFF4444)
                      : Colors.white,
                  fontSize: 15,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: Colors.grey.shade600,
              ),
              onTap: item.onTap,
            );
          }).toList(),
        ),
      ),
    );
  }
}

enum _DocStatus { approved, expiring, pending }

class _DocumentStatus {
  final String title;
  final _DocStatus status;
  final String expiry;

  const _DocumentStatus({
    required this.title,
    required this.status,
    required this.expiry,
  });
}

class _MenuItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });
}
