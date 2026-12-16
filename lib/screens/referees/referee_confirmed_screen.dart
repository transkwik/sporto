import 'package:flutter/material.dart';
import '../../models/referee_info.dart';
import 'referee_booking_details_screen.dart';

class RefereeConfirmedScreen extends StatelessWidget {
  const RefereeConfirmedScreen({super.key, required this.draft});
  final RefereeBookingDraft draft;
  @override
  Widget build(BuildContext context) {
    final b = draft.booking;
    if (b == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Booking unavailable.')),
      );
    }
    return RefereeBookingDetailsScreen(bookingId: b.id, initialBooking: b);
  }
}
