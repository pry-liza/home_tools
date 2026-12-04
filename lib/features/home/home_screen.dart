import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onNavigateToCatalog;
  final VoidCallback? onNavigateToPlaces;
  final VoidCallback? onNavigateToHistory;

  const HomeScreen({
    super.key,
    this.onNavigateToCatalog,
    this.onNavigateToPlaces,
    this.onNavigateToHistory,
  });

  static const int _totalTools = 12;
  static const int _inUseTools = 3;
  static const int _needsRepairTools = 2;

  static const _recentActivities = [
    {
      'title': 'Screwdriver set',
      'subtitle': 'Taken · Maria',
      'date': '30.09.2026',
    },
    {
      'title': 'Brushes, set',
      'subtitle': 'Taken · Oleh',
      'date': '29.09.2026',
    },
    {
      'title': 'Drill/screwdriver',
      'subtitle': 'Taken · Oleh',
      'date': '28.09.2026',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Шапка профілю користувача з реальними даними із FirebaseAuth
            Builder(
              builder: (context) {
                final user = FirebaseAuth.instance.currentUser;
                final userName = (user?.displayName != null && user!.displayName!.isNotEmpty)
                    ? user.displayName!
                    : 'Oleh';
                final photoUrl = user?.photoURL;

                return Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppTheme.primaryYellow,
                      backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                          ? NetworkImage(photoUrl)
                          : null,
                      child: (photoUrl == null || photoUrl.isEmpty)
                          ? const Icon(Icons.person, color: AppTheme.darkCharcoal)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Good morning,',
                          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        ),
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkCharcoal,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Велика темна картка "Total tools"
            GestureDetector(
              onTap: onNavigateToCatalog,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.darkCharcoal,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total tools',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$_totalTools',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white, size: 28),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Два індикатори статусів
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onNavigateToHistory,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryYellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$_inUseTools',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkCharcoal,
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: AppTheme.darkCharcoal),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'In progress /\nborrowed',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.darkCharcoal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: onNavigateToCatalog,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$_needsRepairTools',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.dangerRed,
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: AppTheme.dangerRed),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Needs repair\n',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.dangerRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Блок "Quick actions"
            const Text(
              'Quick actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkCharcoal,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildQuickActionCard(
                  icon: Icons.add_box_outlined,
                  label: 'New tool',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Перехід до створення інструмента (Лаб. №5)')),
                    );
                  },
                ),
                const SizedBox(width: 10),
                _buildQuickActionCard(
                  icon: Icons.front_hand_outlined,
                  label: 'Record loan',
                  onTap: onNavigateToHistory,
                ),
                const SizedBox(width: 10),
                _buildQuickActionCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Review\ncabinets',
                  onTap: onNavigateToPlaces,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Блок "Recent activity"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkCharcoal,
                  ),
                ),
                TextButton(
                  onPressed: onNavigateToHistory,
                  child: const Text(
                    'All',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentActivities.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1, color: AppTheme.borderLight),
                itemBuilder: (context, index) {
                  final item = _recentActivities[index];
                  return ListTile(
                    leading: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryYellow,
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      item['title']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppTheme.darkCharcoal,
                      ),
                    ),
                    subtitle: Text(
                      item['subtitle']!,
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                    ),
                    trailing: Text(
                      item['date']!,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 96,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: AppTheme.darkCharcoal, size: 24),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkCharcoal,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}