import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../widgets/page_header.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final theme = Get.find<ThemeController>();
    final user = auth.profile.value;
    final email = auth.firebaseUser.value?.email ?? '-';
    final name = user?.name ?? email;
    final role = user?.role ?? '-';
    final timezone = user?.timezone ?? '';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PageHeader(title: 'Profile', showBack: true),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const CircleAvatar(radius: 30, child: Icon(Icons.person_outline)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: Theme.of(context).textTheme.titleMedium),
                                    const SizedBox(height: 4),
                                    Text(email, style: Theme.of(context).textTheme.bodySmall),
                                    if (role.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          Chip(
                                            avatar: const Icon(Icons.verified_user, size: 18),
                                            label: Text('Role: $role'),
                                          ),
                                          if (timezone.isNotEmpty)
                                            Chip(
                                              avatar: const Icon(Icons.schedule, size: 18),
                                              label: Text('TZ: $timezone'),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              FilledButton.icon(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  auth.signOut();
                                },
                                icon: const Icon(Icons.logout),
                                label: const Text('Sign out'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Removed role switch section as requested
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Preferences', style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 12),
                          Obx(() {
                            final isDark = theme.isDarkMode;
                            return SwitchListTile.adaptive(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Dark mode'),
                              subtitle: Text(isDark ? 'On' : 'Off'),
                              value: isDark,
                              onChanged: (v) {
                                HapticFeedback.lightImpact();
                                theme.toggleDark(v);
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Tutor shortcuts (visible when role == tutor)
                  if (role == 'tutor')
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.school_outlined),
                                const SizedBox(width: 8),
                                Text('Tutor Tools', style: Theme.of(context).textTheme.titleSmall),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.event_available_outlined),
                              title: const Text('Manage Availability'),
                              subtitle: const Text('Publish, close, or delete time slots'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Get.toNamed('/availability'),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.list_alt_outlined),
                              title: const Text('View Sessions'),
                              subtitle: const Text('Upcoming and past tutoring sessions'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Get.toNamed('/tutor-sessions'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Role switch removed: helper method deleted as well
}
