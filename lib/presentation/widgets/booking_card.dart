import 'package:flutter/material.dart';

import '../../data/models/booking_model.dart';
import '../../utils/time_utils.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final List<Widget>? actions;
  const BookingCard({super.key, required this.booking, this.actions});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.schedule),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${TimeUtils.formatLocal(booking.startUTC)} - ${TimeUtils.formatLocal(booking.endUTC)}',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Tutor: ${booking.tutorId} • Status: ${booking.status}'),
                ],
              ),
            ),
            if (actions != null) ...actions!,
          ],
        ),
      ),
    );
  }
}
