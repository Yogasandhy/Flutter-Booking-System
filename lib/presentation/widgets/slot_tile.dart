import 'package:flutter/material.dart';

import '../../data/models/availability_model.dart';
import '../../utils/time_utils.dart';

class SlotTile extends StatelessWidget {
  final AvailabilityWindow slot;
  final VoidCallback? onTap;
  const SlotTile({super.key, required this.slot, this.onTap});

  @override
  Widget build(BuildContext context) {
    final duration = slot.endUTC.difference(slot.startUTC);
    final mins = duration.inMinutes;
    final durLabel = mins % 60 == 0
        ? '${duration.inHours}h'
        : '${duration.inHours}h ${mins % 60}m';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
          child: Icon(Icons.schedule, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(TimeUtils.formatLocal(slot.startUTC)),
        subtitle: Text('${TimeUtils.formatLocal(slot.endUTC)} • $durLabel'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
