import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/tutor_controller.dart';
import '../../utils/time_utils.dart';
import '../widgets/page_header.dart';

class AvailabilityPage extends StatefulWidget {
  const AvailabilityPage({super.key});

  @override
  State<AvailabilityPage> createState() => _AvailabilityPageState();
}

class _AvailabilityPageState extends State<AvailabilityPage> {

  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthController>();
    final tutorId = auth.profile.value?.uid ?? auth.firebaseUser.value?.uid ?? '';
    if (tutorId.isNotEmpty) {
      // Show both open/closed and include past slots for full management view
      Get.find<TutorController>().bindMyAvailability(tutorId, onlyOpen: false, onlyFuture: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Get.find<TutorController>();
    final auth = Get.find<AuthController>();
    final tutorId = auth.profile.value?.uid ?? auth.firebaseUser.value?.uid ?? '';
    return Scaffold(
      body: SafeArea(
        child: Column(
        children: [
          const PageHeader(title: 'Availability', showBack: true),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() => ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: t.myAvailability.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final a = t.myAvailability[index];
                    final isOpen = a.status == 'open';
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isOpen ? Colors.green.withValues(alpha: 0.12) : Colors.grey.withValues(alpha: 0.12),
                        child: Icon(isOpen ? Icons.lock_open : Icons.lock_outline, color: isOpen ? Colors.green : Colors.grey),
                      ),
                      title: Text('${TimeUtils.formatLocal(a.startUTC)} - ${TimeUtils.formatLocal(a.endUTC)}'),
                      subtitle: Text('Status: ${a.status} • capacity ${a.capacity}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isOpen)
                            IconButton(
                              onPressed: () async {
                                await t.closeAvailability(tutorId: tutorId, windowId: a.id);
                              },
                              icon: const Icon(Icons.visibility_off_outlined),
                              tooltip: 'Close',
                            )
                          else
                            IconButton(
                              onPressed: () async {
                                await t.reopenAvailability(tutorId: tutorId, windowId: a.id);
                              },
                              icon: const Icon(Icons.refresh_outlined),
                              tooltip: 'Reopen',
                            ),
                          IconButton(
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete slot?'),
                                  content: const Text('This action cannot be undone.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await t.deleteAvailability(tutorId: tutorId, windowId: a.id);
                              }
                            },
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                    );
                  },
                )),
          ),
        ],
      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSlot(context, tutorId, t),
        icon: const Icon(Icons.add),
        label: const Text('Add Slot'),
      ),
    );
  }

  Future<void> _openAddSlot(BuildContext context, String tutorId, TutorController t) async {
    DateTime nowLocal = DateTime.now();
    // Round up to nearest 30 minutes
    int addMinutes = (30 - nowLocal.minute % 30) % 30;
    if (addMinutes == 0 && nowLocal.second > 0) addMinutes = 30;
    final defaultStartLocal = DateTime(
      nowLocal.year,
      nowLocal.month,
      nowLocal.day,
      nowLocal.hour,
      nowLocal.minute,
    ).add(Duration(minutes: addMinutes));
    DateTime? start = defaultStartLocal.toUtc();
    DateTime? end = defaultStartLocal.add(const Duration(hours: 1)).toUtc();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: StatefulBuilder(builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add Availability', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: start!.toLocal(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date == null) return;
                          final initial = start!.toLocal();
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
                          );
                          if (time == null) return;
                          setState(() {
                            final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                            start = picked.toUtc();
                            // Auto-extend end to 1h after start if end is before/equal start
                            final endLocal = end?.toLocal();
                            if (endLocal == null || !picked.isBefore(endLocal)) {
                              end = picked.add(const Duration(hours: 1)).toUtc();
                            }
                          });
                        },
                        child: Text('Start: ${TimeUtils.formatLocal(start!)}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: (start ?? DateTime.now().toUtc()).toLocal(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (date == null) return;
                          final base = (start ?? DateTime.now().toUtc()).toLocal().add(const Duration(hours: 1));
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(hour: base.hour, minute: base.minute),
                          );
                          if (time == null) return;
                          setState(() {
                            end = DateTime(date.year, date.month, date.day, time.hour, time.minute).toUtc();
                          });
                        },
                        child: Text('End: ${TimeUtils.formatLocal(end!)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    const SizedBox(width: 8),
                    FilledButton(
                        onPressed: start != null && end != null && end!.isAfter(start!)
                            ? () => Navigator.pop(context, true)
                            : null,
                        child: const Text('Save')),
                  ],
                )
              ],
            ),
          );
        }),
      ),
    );
    if (ok == true && start != null && end != null) {
      if (!end!.isAfter(start!)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('End time must be after start time')));
        return;
      }
      await t.publishAvailability(tutorId: tutorId, startUTC: start!, endUTC: end!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Availability published')));
    }
  }
}
