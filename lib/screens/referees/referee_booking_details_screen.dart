import 'package:sporto/screens/referees/providers/referee_booking_provider.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../models/booking_service.dart';
import '../../core/widgets/referee_otp.dart';
import 'booking_history.dart';
import 'referee_payment_screen.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_extend_booking_screen.dart';

/// Booking Details screen integrated with `GET referee-booking/{bookingId}`.
class RefereeBookingDetailsScreen extends StatefulWidget {
  const RefereeBookingDetailsScreen({
    super.key,
    required this.bookingId,
    this.initialBooking,
  });

  final int bookingId;
  final RefereeBookingReceipt? initialBooking;

  @override
  State<RefereeBookingDetailsScreen> createState() =>
      _RefereeBookingDetailsScreenState();
}

class _RefereeBookingDetailsScreenState
    extends State<RefereeBookingDetailsScreen>
    with WidgetsBindingObserver {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFE3A93D);
  static const _blue = Color(0xFF4EB4E8);

  static const _pink = Color(0xFFE056C1);
  static const _red = Color(0xFFE35A4A);
  static const _orange = Color(0xFFFF8A4C);
  static const _card = Color(0xFF141820);

  RefereeBookingReceipt? _booking;
  bool _loading = false;
  String? _error;
  BookingSession? _session;
  String? _sessionError;
  bool _busy = false;
  Timer? _timer;
  int _ticks = 0;
  int? _previousSeconds;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _booking = widget.initialBooking;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchBookingDetails();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted ||
          _busy ||
          _loading ||
          ModalRoute.of(context)?.isCurrent != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      final session = _session;
      if (session == null || !session.open) return;
      setState(() {});
      final cutoff = (_previousSeconds ?? 0) > 0 && session.remaining == 0;
      _previousSeconds = session.remaining;
      if (++_ticks >= 15 || cutoff) {
        _fetchBookingDetails();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _fetchBookingDetails();
  }

  Future<void> _fetchBookingDetails() async {
    if (_loading || !mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final provider = context.read<RefereeBookingProvider>();
      final (b, session, problem) = await provider.details(widget.bookingId);
      if (!mounted) return;
      setState(() {
        _booking = b;
        if (problem == null ||
            b.sessionStartedAt != null && _session?.unstarted == true ||
            b.sessionStatus != null && b.sessionStatus != _session?.state ||
            b.bookingStatus != _session?.status) {
          _session = session;
        }
        _sessionError = problem;
        _ticks = 0;
        _previousSeconds = _session?.remaining;
      });
    } on FormatException catch (e) {
      if (mounted) {
        _ticks = 0;
        if (_booking == null) {
          setState(() => _error = e.message);
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(e.message),
                action: SnackBarAction(
                  label: 'Retry',
                  onPressed: () {
                    if (mounted) _fetchBookingDetails();
                  },
                ),
              ),
            );
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _change(bool end) async {
    if (_busy || _loading) return;
    final id = widget.bookingId;
    final title = end ? 'End session' : 'Cancel booking';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$title #$id?'),
        content: Text(
          end
              ? 'This ends only this session. Unused time is not refunded.'
              : 'This applies only to this booking. Refunds will appear once recorded.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Go back'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(title),
          ),
        ],
      ),
    );
    if (!mounted || ok != true || _busy) return;
    setState(() => _busy = true);
    try {
      final provider = context.read<RefereeBookingProvider>();
      if (end) {
        await provider.endBookingSession(id);
      } else {
        await provider.cancelBooking(id);
      }
      if (!mounted) return;
      await _fetchBookingDetails();
    } on FormatException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
        await _fetchBookingDetails();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _visit(Widget page) async {
    if (_busy || _loading) return;
    setState(() => _busy = true);
    final result = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (!mounted) return;
    if (result is RefereeBookingReceipt) {
      await _fetchBookingDetails();
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RefereeBookingDetailsScreen(
            bookingId: result.id,
            initialBooking: result,
          ),
        ),
      );
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _fetchBookingDetails();
  }

  String _titleCaseStatus(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return 'Unavailable';
    if (s.contains(' ') || s != s.toUpperCase()) return s;
    return s
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0]}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  Color _bookingStatusColor(RefereeBookingReceipt b) {
    final s = '${b.displayStatus ?? b.bookingStatus} ${b.paymentStatus}'
        .toUpperCase();
    if (s.contains('EXPIRED') ||
        s.contains('CANCEL') ||
        s.contains('FAIL') ||
        s.contains('REJECT')) {
      return _red;
    }
    if (s.contains('COMPLETED') || s.contains('CONFIRMED')) {
      return _mint;
    }
    if (s.contains('ONGOING') ||
        s.contains('IN_PROGRESS') ||
        s.contains('STARTED')) {
      return _blue;
    }
    return _orange;
  }

  IconData _bookingStatusIcon(RefereeBookingReceipt b) {
    final c = _bookingStatusColor(b);
    if (c == _red) return Icons.cancel_outlined;
    if (c == _mint) return Icons.check_circle_outline_rounded;
    return Icons.access_time_rounded;
  }

  Color _paymentStatusColor(String paymentStatus) {
    final s = paymentStatus.toUpperCase();
    if (s.contains('PAID') ||
        s.contains('SUCCESS') ||
        s.contains('CONFIRMED')) {
      return _mint;
    }
    if (s.contains('FAIL') ||
        s.contains('EXPIRED') ||
        s.contains('CANCEL') ||
        s.contains('REFUND')) {
      return _red;
    }
    return _gold;
  }

  String _bookingLocationText(RefereeBookingReceipt b) {
    final parts = <String>[
      if (b.area != null && b.area!.trim().isNotEmpty) b.area!.trim(),
      if (b.city != null && b.city!.trim().isNotEmpty) b.city!.trim(),
      if (b.state != null && b.state!.trim().isNotEmpty) b.state!.trim(),
    ];
    if (parts.isNotEmpty) return parts.join(', ');
    if (b.addressLine != null && b.addressLine!.trim().isNotEmpty) {
      return b.addressLine!.trim();
    }
    if (b.venueName != null && b.venueName!.trim().isNotEmpty) {
      return b.venueName!.trim();
    }
    return 'Unavailable';
  }

  Future<void> _openInMaps(RefereeBookingReceipt b) async {
    Uri uri;
    if (b.latitude != null && b.longitude != null) {
      uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${b.latitude},${b.longitude}',
      );
    } else {
      final query = b.fullLocationLabel.isNotEmpty
          ? b.fullLocationLabel
          : (b.venueName ?? b.city ?? '');
      if (query.isEmpty) return;
      uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
      );
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final booking = _booking;

    return Scaffold(
      backgroundColor: _pageBg,
      body: ColoredBox(
        color: _pageBg,
        child: SafeArea(
          child: Column(
            children: [
              // Top App Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: Row(
                  children: [
                    GlassBackButton(onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: 10),
                    Text(
                      'Booking Details',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (_loading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _gold,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: _mint,
                  backgroundColor: _card,
                  onRefresh: _fetchBookingDetails,
                  child: _buildBody(booking),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(RefereeBookingReceipt? b) {
    if (b == null && _loading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 180),
          Center(child: CircularProgressIndicator(color: _mint)),
        ],
      );
    }

    if (b == null && _error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          const SizedBox(height: 140),
          const Icon(Icons.wifi_off_rounded, color: Colors.white38, size: 36),
          const SizedBox(height: 12),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: GoogleFonts.quicksand(
              color: Colors.white60,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: _fetchBookingDetails,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF242B35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (b == null) {
      return const SizedBox.shrink();
    }

    final statusColor = _bookingStatusColor(b);
    final statusIcon = _bookingStatusIcon(b);
    final statusLabel = _titleCaseStatus(b.displayStatus ?? b.bookingStatus);
    final hasRefereeName =
        (b.refereeName ?? b.selectedRefereeName)?.trim().isNotEmpty == true;
    final refName =
        (b.refereeName ?? b.selectedRefereeName)?.trim() ??
        (b.refereeAssignmentPending ? 'To Be Assigned' : 'Unavailable');
    final refPhoto = b.refereePhoto ?? b.selectedRefereePhoto;
    final sport = b.sportName ?? 'Unavailable';
    final durationDisplay = b.bookingType?.toUpperCase() == 'DAILY'
        ? 'Full Day'
        : (b.formattedDurationLabel ?? 'Unavailable');
    final locationDisplay = _bookingLocationText(b);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // 1. Referee Header Card
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF281534), Color(0xFF191224)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF3E224F)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Referee',
                    style: GoogleFonts.quicksand(
                      color: Colors.white54,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Icon(statusIcon, size: 13, color: statusColor),
                  const SizedBox(width: 4),
                  Text(
                    statusLabel,
                    style: GoogleFonts.quicksand(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _BookingDetailAvatar(
                    name: hasRefereeName ? refName : null,
                    photoUrl: refPhoto,
                    pending: b.refereeAssignmentPending,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          refName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.quicksand(
                            color: hasRefereeName ? _pink : Colors.white,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sport,
                          style: GoogleFonts.quicksand(
                            color: _mint,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Schedule Card
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: const Color(0xFF171612),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF5A4824)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Schedule  •  ${b.bookingNumber.isNotEmpty ? b.bookingNumber : 'Unavailable'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.quicksand(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ScheduleColumn(
                      value: b.formattedDateLabel ?? 'Unavailable',
                      label: 'Date',
                      align: CrossAxisAlignment.start,
                    ),
                  ),
                  Expanded(
                    child: _ScheduleColumn(
                      value: b.formattedStartTimeLabel ?? 'Unavailable',
                      label: 'Start Time',
                      align: CrossAxisAlignment.center,
                    ),
                  ),
                  Expanded(
                    child: _ScheduleColumn(
                      value: durationDisplay,
                      label: 'Booking',
                      align: CrossAxisAlignment.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        _servicePanel(b),
        const SizedBox(height: 14),
        // 4. Venue / Tournament + Booking Location Two-Tone Card
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF2B3524)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Upper Olive Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                color: const Color(0xFF332E19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Tournament',
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          b.formattedDateLabel ?? 'Unavailable',
                          style: GoogleFonts.quicksand(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      b.venueName ?? 'Unavailable',
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        text: 'Team: ',
                        style: GoogleFonts.quicksand(
                          color: Colors.white54,
                          fontSize: 12.5,
                        ),
                        children: [
                          TextSpan(
                            text: b.teamName ?? 'Unavailable',
                            style: GoogleFonts.quicksand(
                              color: _mint,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Lower Dark Green Location Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
                color: const Color(0xFF0E1D18),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Booking Location',
                            style: GoogleFonts.quicksand(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: _mint,
                                size: 16,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  locationDisplay,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => _openInMaps(b),
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C2822),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.near_me_rounded,
                          color: _gold,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // 5. Payment Section (matches design: Status, Referee Fee, Platform Fee, Total Paid)
        Text(
          'Payment',
          style: GoogleFonts.quicksand(
            color: _blue,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF252A33)),
          ),
          child: Column(
            children: [
              _DetailRow(
                label: 'Status',
                value: _titleCaseStatus(b.paymentStatus),
                valueColor: _paymentStatusColor(b.paymentStatus),
              ),
              const SizedBox(height: 8),
              _DetailRow(label: 'Referee Fee', value: b.refereeFeeLabel),
              const SizedBox(height: 8),
              _DetailRow(label: 'Platform Fee', value: b.platformFeeLabel),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(color: Color(0xFF2A3140), height: 1),
              ),
              Row(
                children: [
                  Text(
                    'Booking total',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    b.totalAmountLabel,
                    style: GoogleFonts.quicksand(
                      color: _gold,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),
        _financials(b),
        TextButton(
          onPressed: () => _visit(PaymentHistory(booking: b)),
          child: const Text(
            'Payment history',
            style: TextStyle(color: Colors.lightBlueAccent),
          ),
        ),
      ],
    );
  }

  Widget _line(String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      value,
      style: const TextStyle(color: Colors.white70, height: 1.4),
    ),
  );
  Widget _financials(RefereeBookingReceipt b) {
    final d = b.serviceData;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (amount(d['expected_referee_fee'], b.currency) != null)
          _line(
            'Expected referee fee · ${amount(d['expected_referee_fee'], b.currency)}',
          ),
        if (field(b.earningStatus) != null)
          _line('Earnings · ${human(b.earningStatus)}'),
        if (amount(d['actual_earning_amount'], b.currency) != null)
          _line(
            'Recorded earnings · ${amount(d['actual_earning_amount'], b.currency)}',
          ),
        if (b.earningWalletTransactionId != null)
          _line('Earning wallet transaction #${b.earningWalletTransactionId}'),
        if (b.earningRecordId != null)
          _line('Earning record #${b.earningRecordId}'),
        if (b.refereeWalletCreditLabel != null)
          _line(
            'Settled referee wallet credit · ${b.refereeWalletCreditLabel}',
          ),
        if (b.cancellationReason != null) _line(b.cancellationReason!),
        if (obj(d['refund']).isNotEmpty)
          _line(refundLabel(obj(d['refund']), b.timezone)),
      ],
    );
  }

  Widget _servicePanel(RefereeBookingReceipt b) {
    final session = _session;
    final d = session?.data ?? b.serviceData;
    final left = session?.remaining;
    final enabled = !_busy && !_loading;
    final child = b.extensionOfBookingId != null;
    final active = b.group.active;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${child ? 'Extension' : 'Booking'} #${b.id}',
            style: const TextStyle(color: _mint, fontWeight: FontWeight.bold),
          ),
          if (b.formattedScheduledWindow != null)
            _line('${b.formattedScheduledWindow} · ${b.timezone ?? 'UTC'}'),
          if (b.bookingStatus == 'REQUESTED')
            _line('Awaiting referee acceptance'),
          if (b.bookingStatus == 'SEARCHING') _line('Finding a referee'),
          if (_sessionError != null) ...[
            _line(_sessionError!),
            TextButton(
              onPressed: enabled ? _fetchBookingDetails : null,
              child: const Text('Refresh session'),
            ),
          ],
          if (session != null && session.open && session.now == null)
            _line('Server time unavailable. Refresh to check session actions.'),
          if (field(d['session_status']) != null)
            _line('Session · ${human(d['session_status'])}'),
          if (field(d['start_authorization_method']) != null)
            _line('Start · ${human(d['start_authorization_method'])}'),
          for (final phase in ['started', 'ended'])
            if (stamp(d['${phase}_at'] ?? d['session_${phase}_at']) != null)
              _line(
                'Session $phase · ${dateLabel(stamp(d['${phase}_at'] ?? d['session_${phase}_at']), b.timezone)}',
              ),
          if (left != null && session?.state == 'STARTED')
            _line(
              'Remaining · ${Duration(seconds: left).toString().split('.').first}',
            ),
          if (child && session?.unstarted == true && session?.open == true) ...[
            _line('The referee starts this extension without another OTP.'),
            if (stamp(d['extension_start_deadline_at']) != null)
              _line(
                'Start before ${dateLabel(stamp(d['extension_start_deadline_at']), b.timezone)}',
              ),
            if (d['extension_start_window_expired'] == true)
              _line(
                'Start window closed. Check payment history for refund updates.',
              ),
            if (d['extension_parent_service_completed'] == false)
              _line('Waiting for the original service to complete.'),
          ],
          for (final k in [
            'extension_start_review_reason',
            'original_start_review_reason',
          ])
            if (field(d[k]) != null) _line('Under review · ${human(d[k])}'),
          if (session?.canIssue == true && !_busy)
            RefereeOtp(id: b.id, refresh: _fetchBookingDetails),
          if (session?.canEnd == true && (active == null || active == b.id))
            FilledButton(
              onPressed: enabled ? () => _change(true) : null,
              child: const Text('End session'),
            ),
          if (session?.canExtend(b.group) == true)
            OutlinedButton(
              onPressed: enabled
                  ? () => _visit(RefereeExtendBookingScreen(booking: b))
                  : null,
              child: const Text(
                'Extend booking',
                style: TextStyle(color: Colors.orangeAccent),
              ),
            ),
          if (b.payable &&
              (session == null || session.status == 'PENDING_PAYMENT') &&
              (!child ||
                  b.scheduledStartAt != null && b.scheduledEndAt != null))
            FilledButton(
              onPressed: enabled
                  ? () => _visit(
                      RefereePaymentScreen(
                        resume: true,
                        draft: RefereeBookingDraft(
                          sport: b.sportName ?? 'Sport',
                          location: b.fullLocationLabel,
                          booking: b,
                          autoMatch: b.bookingMethod == 'QUICK',
                          dateLabel: b.formattedDateLabel ?? '—',
                          timeLabel: b.formattedStartTimeLabel ?? '—',
                          durationLabel: b.formattedDurationLabel ?? '—',
                        ),
                      ),
                    )
                  : null,
              child: Text('Review payment · ${b.totalAmountLabel}'),
            )
          else if (b.bookingStatus == 'PENDING_PAYMENT')
            _line('Price or schedule unavailable. Pull down to refresh.'),
          if (session?.canCancel == true)
            TextButton(
              onPressed: enabled ? () => _change(false) : null,
              child: const Text(
                'Cancel booking',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          BookingLinks(
            booking: b,
            open: (id) => _visit(RefereeBookingDetailsScreen(bookingId: id)),
          ),
        ],
      ),
    );
  }
}

class _BookingDetailAvatar extends StatelessWidget {
  const _BookingDetailAvatar({this.name, this.photoUrl, this.pending = false});

  final String? name;
  final String? photoUrl;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final trimmed = name?.trim() ?? '';
    Widget fallback;
    if (trimmed.isEmpty) {
      fallback = Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        color: const Color(0xFF242A34),
        child: Icon(
          pending ? Icons.person_search_rounded : Icons.person_outline_rounded,
          color: AppColors.mintGreen,
          size: 24,
        ),
      );
    } else {
      final parts = trimmed.split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
      final initials = parts.length >= 2
          ? '${parts.first[0]}${parts.elementAt(1)[0]}'
          : trimmed[0];
      fallback = Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        color: const Color(0xFF2A241C),
        child: Text(
          initials.toUpperCase(),
          style: GoogleFonts.quicksand(
            color: AppColors.amberAccent,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    final url = photoUrl?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}

class _ScheduleColumn extends StatelessWidget {
  const _ScheduleColumn({
    required this.value,
    required this.label,
    required this.align,
  });

  final String value;
  final String label;
  final CrossAxisAlignment align;

  static const _gold = Color(0xFFE3A93D);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.quicksand(
            color: _gold,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 11.5),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor = Colors.white,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.quicksand(
              color: valueColor,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
