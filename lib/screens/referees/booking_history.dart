import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import '../../models/booking_service.dart';
import '../../models/referee_info.dart';

String refundLabel(Json refund, String? zone) {
  if (refund.isEmpty) return '';
  final simulated = refund['simulated'];
  return [
    simulated == true ? 'Simulated refund · no wallet credit' : 'Refund',
    human(refund['status']),
    amount(refund['amount'], refund['currency']) ?? 'Amount unavailable',
    if (stamp(refund['refunded_at']) != null)
      dateLabel(stamp(refund['refunded_at']), zone),
    if (field(refund['reason']) != null) field(refund['reason']),
    if (simulated == false &&
        field(refund['wallet_transaction_reference']) != null)
      'Wallet reference ${field(refund['wallet_transaction_reference'])}',
  ].join(' · ');
}

class PaymentHistory extends StatefulWidget {
  const PaymentHistory({super.key, required this.booking});
  final RefereeBookingReceipt booking;
  @override
  State<PaymentHistory> createState() => _PaymentHistoryState();
}

class _PaymentHistoryState extends State<PaymentHistory> {
  late final _results = context.read<RefereeBookingProvider>().payments(
    widget.booking.id,
  );
  final _scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _results.fetch(isRefresh: true);
    });
    _scroll.addListener(() {
      if (_scroll.position.extentAfter <= 200 &&
          _results.error == null &&
          _results.hasMore &&
          !_results.loading) {
        _results.fetch();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<RefereeBookingProvider>();
    final attempts = _results.items;
    final loading = _results.loading,
        more = _results.hasMore,
        error = _results.error;
    final booking = widget.booking;
    return Scaffold(
      backgroundColor: const Color(0xff0b0d12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text('Payments · ${booking.bookingNumber}'),
      ),
      body: RefreshIndicator(
        onRefresh: () => _results.fetch(isRefresh: true),
        child: ListView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            for (final p in attempts)
              ListTile(
                title: Text(
                  '${human(p['payment_status'])} · ${amount(p['total_amount'] ?? p['amount'], p['currency'] ?? booking.currency) ?? 'Amount unavailable'}',
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  [
                    if (field(p['id']) != null) 'Attempt #${field(p['id'])}',
                    if (field(p['payment_method']) != null)
                      human(p['payment_method']),
                    if (stamp(p['verified_at'] ?? p['created_at']) != null)
                      dateLabel(
                        stamp(p['verified_at'] ?? p['created_at']),
                        booking.timezone,
                      ),
                    if (field(p['failure_reason']) != null)
                      field(p['failure_reason']),
                    if (obj(p['refund']).isNotEmpty)
                      refundLabel(obj(p['refund']), booking.timezone),
                  ].join('\n'),
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            if (loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (error != null || attempts.isEmpty)
                Text(
                  error ?? 'No payment attempts for this booking.',
                  style: const TextStyle(color: Colors.white70),
                ),
              if (more)
                TextButton(
                  onPressed: () => _results.fetch(),
                  child: Text(error == null ? 'Load more' : 'Retry'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class BookingLinks extends StatelessWidget {
  const BookingLinks({super.key, required this.booking, required this.open});
  final RefereeBookingReceipt booking;
  final ValueChanged<int> open;
  @override
  Widget build(BuildContext context) {
    final group = booking.group;
    final linked = <int, Json>{
      if (booking.extensionOfBookingId != null)
        booking.extensionOfBookingId!: {},
      for (final item in group.services) validId(item['booking_id'])!: item,
    };
    if (linked.isEmpty &&
        group.minutes == null &&
        group.extensionMinutes == null &&
        group.originalMatchId == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (group.minutes != null)
          Text(
            'Confirmed duration · ${group.minutes} min',
            style: const TextStyle(color: Colors.white),
          ),
        if (group.extensionMinutes != null)
          Text(
            'Confirmed extensions · ${group.extensionMinutes} min',
            style: const TextStyle(color: Colors.white),
          ),
        if (group.originalMatchId != null)
          Text(
            'Original match #${group.originalMatchId}',
            style: const TextStyle(color: Colors.white),
          ),
        for (final entry in linked.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: entry.key == booking.id ? null : () => open(entry.key),
            trailing: entry.key == booking.id
                ? null
                : const Icon(Icons.chevron_right, color: Colors.white60),
            title: Text(
              '${entry.key == (booking.extensionOfBookingId ?? booking.id) ? 'Original' : 'Extension'} #${entry.key}${group.active == entry.key ? ' · Active' : ''}',
              style: const TextStyle(color: Colors.lightBlueAccent),
            ),
            subtitle: Text(
              [
                for (final k in [
                  'booking_status',
                  'payment_status',
                  'session_status',
                ])
                  if (field(entry.value[k]) != null) human(entry.value[k]),
                for (final k in ['confirmed', 'cancelled', 'refunded'])
                  if ((integer(entry.value['${k}_duration_minutes']) ?? 0) > 0)
                    '${entry.value['${k}_duration_minutes']} min $k',
                if (integer(entry.value['actual_service_duration_seconds']) !=
                    null)
                  'Served ${entry.value['actual_service_duration_seconds']} s',
              ].join(' · '),
              style: const TextStyle(color: Colors.white70),
            ),
          ),
      ],
    );
  }
}
