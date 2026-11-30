import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/apiServices/user_api.dart';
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
    extends State<RefereeBookingDetailsScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFE3A93D);
  static const _blue = Color(0xFF4EB4E8);
  static const _skyBtn = Color(0xFF5CC4F5);
  static const _pink = Color(0xFFE056C1);
  static const _red = Color(0xFFE35A4A);
  static const _orange = Color(0xFFFF8A4C);
  static const _card = Color(0xFF141820);

  RefereeBookingReceipt? _booking;
  bool _loading = false;
  String? _error;
  bool _showSessionOtp = false;

  @override
  void initState() {
    super.initState();
    _booking = widget.initialBooking;
    if (_booking?.sessionOtp != null) {
      _showSessionOtp = true;
    }
    _fetchBookingDetails();
  }

  Future<void> _fetchBookingDetails() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await UserApis().getRefereeBookingDetail(widget.bookingId);
      if (!mounted) return;

      if (res is Map && res['success'] == true && res['data'] is Map) {
        final parsed = RefereeBookingReceipt.fromJson(
          Map<String, dynamic>.from(res['data'] as Map),
          serverMessage: res['message']?.toString(),
        );
        setState(() {
          _booking = parsed;
          if (parsed.sessionOtp != null) {
            _showSessionOtp = true;
          }
          _loading = false;
          _error = null;
        });
        return;
      }

      String? msg;
      if (res is Map) {
        msg = (res['message'] ?? res['error'])?.toString().trim();
      }
      setState(() {
        _loading = false;
        if (_booking == null) {
          _error = (msg != null && msg.isNotEmpty)
              ? msg
              : 'Could not load booking details.';
        }
      });
    } catch (e) {
      log('Booking detail error: $e', name: 'REFEREE_BOOKING_DETAIL');
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (_booking == null) {
          _error = 'Could not load booking details. Tap to retry.';
        }
      });
    }
  }

  String _titleCaseStatus(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return 'No data';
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
    return 'No data';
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

  /// Extend Booking is hidden for cancelled, expired, or completed bookings,
  /// and visible for all other booking statuses.
  bool _canExtendBooking(RefereeBookingReceipt b) {
    final s = '${b.bookingStatus} ${b.displayStatus ?? ''}'.toUpperCase();
    if (s.contains('CANCEL') ||
        s.contains('EXPIRED') ||
        s.contains('COMPLETED')) {
      return false;
    }
    return true;
  }

  Future<void> _openExtendBooking(RefereeBookingReceipt b) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RefereeExtendBookingScreen(booking: b),
      ),
    );
    if (mounted) _fetchBookingDetails();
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
          Center(
            child: CircularProgressIndicator(color: _mint),
          ),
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
    final refName = (b.refereeName ?? b.selectedRefereeName)?.trim() ??
        (b.refereeAssignmentPending ? 'To Be Assigned' : 'No data');
    final refPhoto = b.refereePhoto ?? b.selectedRefereePhoto;
    final sport = b.sportName ?? 'No data';
    final durationDisplay = b.bookingType?.toUpperCase() == 'DAILY'
        ? 'Full Day'
        : (b.formattedDurationLabel ?? 'No data');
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
                'Schedule  •  ${b.bookingNumber.isNotEmpty ? b.bookingNumber : 'No data'}',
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
                      value: b.formattedDateLabel ?? 'No data',
                      label: 'Date',
                      align: CrossAxisAlignment.start,
                    ),
                  ),
                  Expanded(
                    child: _ScheduleColumn(
                      value: b.formattedStartTimeLabel ?? 'No data',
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

        // 3. Start Session OTP Card (shown when toggled or when sessionOtp exists)
        if (_showSessionOtp) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1722),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF3B8AC4), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B8AC4).withValues(alpha: 0.16),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'Start Session OTP',
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Share this OTP with your referee to start the session.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: 210,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF152230),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    b.sessionOtp ?? 'No data',
                    style: GoogleFonts.quicksand(
                      color: _skyBtn,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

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
                          b.formattedDateLabel ?? 'No data',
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
                      b.venueName ?? 'No data',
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
                            text: b.teamName ?? 'No data',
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
              _DetailRow(
                label: 'Referee Fee',
                value: b.refereeFeeLabel,
              ),
              const SizedBox(height: 8),
              _DetailRow(
                label: 'Platform Fee',
                value: b.platformFeeLabel,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(color: Color(0xFF2A3140), height: 1),
              ),
              Row(
                children: [
                  Text(
                    'Total Paid',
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

        // 6. Action Buttons (hidden for cancelled, expired, or completed)
        if (_canExtendBooking(b)) ...[
          const SizedBox(height: 22),
          if (!_showSessionOtp) ...[
            Center(
              child: GestureDetector(
                onTap: () => setState(() => _showSessionOtp = true),
                child: Container(
                  width: 240,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _skyBtn,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: _skyBtn.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    'Start Session',
                    style: GoogleFonts.quicksand(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: () => _openExtendBooking(b),
                child: Container(
                  width: 240,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1414),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF4A251D)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: Color(0xFFE3654A),
                        size: 17,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Extend Booking',
                        style: GoogleFonts.quicksand(
                          color: const Color(0xFFE3654A),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C222B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF2C3542)),
                  ),
                  child: Text(
                    'Cancel Booking',
                    style: GoogleFonts.quicksand(
                      color: Colors.white60,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ] else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C222B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2C3542)),
                    ),
                    child: Text(
                      'Cancel Booking',
                      style: GoogleFonts.quicksand(
                        color: Colors.white60,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _openExtendBooking(b),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1414),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF4A251D)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          color: Color(0xFFE3654A),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Extend Booking',
                          style: GoogleFonts.quicksand(
                            color: const Color(0xFFE3654A),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ],
    );
  }
}

class _BookingDetailAvatar extends StatelessWidget {
  const _BookingDetailAvatar({
    this.name,
    this.photoUrl,
    this.pending = false,
  });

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
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 11.5,
          ),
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
          style: GoogleFonts.quicksand(
            color: Colors.white54,
            fontSize: 13,
          ),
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
