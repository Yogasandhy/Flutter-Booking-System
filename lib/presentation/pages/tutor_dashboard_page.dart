import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../controllers/tutor_controller.dart';
import '../../utils/time_utils.dart';

class TutorDashboardPage extends StatefulWidget {
  const TutorDashboardPage({super.key});

  @override
  State<TutorDashboardPage> createState() => _TutorDashboardPageState();
}

class _TutorDashboardPageState extends State<TutorDashboardPage> {
  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthController>();
    final tutorId = auth.profile.value?.uid ?? auth.firebaseUser.value?.uid ?? '';
    if (tutorId.isNotEmpty) {
      Get.find<TutorController>().bindMySessions(tutorId);
      Get.find<TutorController>().bindMyAvailability(tutorId);
    }
  }

  @override
  Widget build(BuildContext context) {
  final t = Get.find<TutorController>();
    return Scaffold(
      body: Obx(() {
        final sessions = t.mySessions;
        final now = DateTime.now().toUtc();
        final startOfDay = DateTime(now.year, now.month, now.day).toUtc();
        final endOfDay = startOfDay.add(const Duration(days: 1));
        final startOfWeek = startOfDay.subtract(Duration(days: startOfDay.weekday - 1)); // Monday
        final endOfWeek = startOfWeek.add(const Duration(days: 7));

  final todayCount = sessions.where((s) => s.status == 'scheduled' && s.startUTC.isAfter(startOfDay) && s.startUTC.isBefore(endOfDay)).length;
  final weekCount = sessions.where((s) => s.status == 'scheduled' && s.startUTC.isAfter(startOfWeek) && s.startUTC.isBefore(endOfWeek)).length;


        return SafeArea(
          top: true,
          child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.school_outlined, size: 36, color: Colors.white),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tutor Dashboard',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text('Manage your availability and sessions',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Get.toNamed(AppRoutes.profile),
                      icon: const Icon(Icons.person_outline, color: Colors.white),
                      tooltip: 'Profile',
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: _StatCard(label: "Today's Sessions", value: todayCount.toString(), icon: Icons.today_outlined)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(label: 'This Week', value: weekCount.toString(), icon: Icons.date_range_outlined)),
                  ],
                ),
              ),
            ),
            // Removed extra Open Slots cards to keep UI simple and focused
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.event_available_outlined)),
                    title: const Text('View Sessions'),
                    subtitle: Text(sessions.isEmpty ? 'No upcoming sessions yet' : 'Next: ${TimeUtils.formatLocal(sessions.first.startUTC)}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Get.toNamed(AppRoutes.tutorSessions),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ));
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.availability),
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Publish'),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 128,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(radius: 22, child: Icon(icon)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
