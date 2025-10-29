import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/time_utils.dart';
import '../../core/app_routes.dart';
import '../controllers/booking_controller.dart';
import '../widgets/page_header.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    Get.find<BookingController>().bindMyBookings();
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<BookingController>();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(title: 'My Bookings', showBack: true),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: const TabBar(
                    tabs: [
                      Tab(text: 'Upcoming'),
                      Tab(text: 'Past'),
                      Tab(text: 'Cancelled'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Obx(() {
                      final list = c.myBookings;
                      final upcoming = list.where((b) => b.status == 'confirmed' && TimeUtils.isUpcoming(b.startUTC)).toList();
                      final past = list.where((b) => b.status == 'confirmed' && !TimeUtils.isUpcoming(b.startUTC)).toList();
                      final cancelled = list.where((b) => b.status == 'cancelled').toList();
                      return TabBarView(children: [
                        _buildList(upcoming, c, true),
                        _buildList(past, c, false),
                        _buildList(cancelled, c, false),
                      ]);
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(List bookings, BookingController c, bool allowActions) {
    if (bookings.isEmpty) return const Center(child: Text('No items'));
    return ListView.separated(
      itemCount: bookings.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final b = bookings[index];
        final messenger = ScaffoldMessenger.of(context);
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 80),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(
                '${TimeUtils.formatLocal(b.startUTC)} - ${TimeUtils.formatLocal(b.endUTC)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                'Tutor: ${b.tutorName ?? b.tutorId} • Status: ${b.status}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: allowActions
                  ? Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () async {
                            final diff = b.startUTC.difference(DateTime.now().toUtc());
                            if (diff.inHours < 24) {
                              messenger.showSnackBar(const SnackBar(content: Text('Free cancellation only >=24h before')));
                              return;
                            }
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Cancel booking?'),
                                content: Text('Session on ${TimeUtils.formatLocal(b.startUTC)} will be cancelled.'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
                                  ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes, cancel')),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await c.cancelBooking(booking: b);
                              if (!mounted) return;
                              messenger.showSnackBar(const SnackBar(content: Text('Booking cancelled')));
                            }
                          },
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Get.toNamed(AppRoutes.tutorDetail, parameters: {'id': b.tutorId}),
                          child: const Text('Rebook'),
                        ),
                      ],
                    )
                  : null,
            ),
          ),
        );
      },
    );
  }
}
