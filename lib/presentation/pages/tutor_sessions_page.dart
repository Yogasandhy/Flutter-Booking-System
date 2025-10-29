import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/time_utils.dart';
import '../../data/models/session_model.dart';
import '../controllers/auth_controller.dart';
import '../controllers/tutor_controller.dart';
import '../widgets/page_header.dart';

class TutorSessionsPage extends StatefulWidget {
  const TutorSessionsPage({super.key});

  @override
  State<TutorSessionsPage> createState() => _TutorSessionsPageState();
}

class _TutorSessionsPageState extends State<TutorSessionsPage> {
  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthController>();
    final tutorId = auth.profile.value?.uid ?? auth.firebaseUser.value?.uid ?? '';
    if (tutorId.isNotEmpty) {
      Get.find<TutorController>().bindMySessions(tutorId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Get.find<TutorController>();
     return Scaffold(
       body: SafeArea(
         child: Column(
           children: [
             const PageHeader(title: 'Upcoming Sessions', showBack: true),
             Expanded(
               child: Obx(() {
        final sessions = t.mySessions;
        if (sessions.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.event_busy_outlined, size: 48),
                    const SizedBox(height: 12),
                    const Text('No sessions yet', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    const Text(
                      'Sessions will appear after a parent books your availability. You can publish new slots in Availability.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => Get.toNamed('/availability'),
                      icon: const Icon(Icons.event_available_outlined),
                      label: const Text('Manage Availability'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return ListView.separated(
          itemCount: sessions.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final SessionModel s = sessions[index];
            final isPast = s.endUTC.isBefore(DateTime.now().toUtc());
            final messenger = ScaffoldMessenger.of(context);
            final actions = <Widget>[];
            if (s.status == 'scheduled' && !isPast) {
              actions.add(
                TextButton(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Cancel session?'),
                        content: Text('This will cancel the session on ${TimeUtils.formatLocal(s.startUTC)} and notify the parent.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
                          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes, cancel')),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await t.cancelSessionAndBookings(s.id);
                      if (!mounted) return;
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Session cancelled')),
                      );
                    }
                  },
                  child: const Text('Cancel'),
                ),
              );
            }
            if (s.status == 'scheduled' && isPast) {
              actions.add(
                TextButton(
                  onPressed: () async {
                    await t.completeSessionAndBookings(s.id);
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Session marked as completed')),
                    );
                  },
                  child: const Text('Mark completed'),
                ),
              );
            }
            return ListTile(
              title: Text('${TimeUtils.formatLocal(s.startUTC)} - ${TimeUtils.formatLocal(s.endUTC)}'),
              subtitle: Text('Status: ${s.status}${s.studentName != null ? ' • ${s.studentName}' : ''}'),
              trailing: actions.isEmpty
                  ? null
                  : Row(mainAxisSize: MainAxisSize.min, children: actions),
            );
          },
        );
      }),
               ),
             ],
           ),
         ),
    );
  }
}
