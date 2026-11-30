import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'referee_hub_screen.dart';

/// Screen 1 of the Extend Booking flow (`POST referee-booking/{id}/extend`).
class RefereeExtendBookingScreen extends StatefulWidget {
  const RefereeExtendBookingScreen({super.key, required this.booking});

  final RefereeBookingReceipt booking;

  @override
  State<RefereeExtendBookingScreen> createState() =>
      _RefereeExtendBookingScreenState();
}

class _RefereeExtendBookingScreenState
    extends State<RefereeExtendBookingScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFF0B429);
  static const _blue = Color(0xFF4EB4E8);
  static const _pink = Color(0xFFE056C1);
  static const _card = Color(0xFF141820);

  int _extraHours = 1;
  static const int _maxExtraHours = 4;
  bool _isSubmitting = false;

  // Cache created extension booking for the same hours so pressing Back from
  // the payment screen and tapping Proceed again does not duplicate the record.
  RefereeBookingReceipt? _createdExtensionBooking;
  int? _createdForHours;

  RefereeBookingReceipt get _b => widget.booking;

  /// Hourly unit rate derived from the booking's referee_fee / duration, or 0.
  double get _hourlyRate {
    final fee = RefereeBookingDraft.parseRupees(_b.refereeFeeLabel);
    final mins = _b.durationMinutes ?? 0;
    if (fee <= 0 || mins <= 0) return 0;
    final hrs = mins / 60.0;
    return hrs > 0 ? (fee / hrs) : 0;
  }

  String _formatInr(num amount) {
    if (amount <= 0) return '0';
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: _b.currency == 'INR' ? '₹' : '${_b.currency} ',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }

  double get _extensionRefereeFee => _hourlyRate * _extraHours;

  double get _extensionPlatformFee {
    final baseRef = RefereeBookingDraft.parseRupees(_b.refereeFeeLabel);
    final basePlat =
        double.tryParse(
          _b.platformFeeLabel.replaceAll(RegExp(r'[^0-9.]'), ''),
        ) ??
        0;
    final ratio = baseRef > 0 ? (basePlat / baseRef) : 0.0;
    return _extensionRefereeFee * ratio;
  }

  double get _extensionTotal => _extensionRefereeFee + _extensionPlatformFee;

  DateTime? get _currentEnd => _b.scheduledEndAt?.toLocal();

  DateTime? get _newEnd => _currentEnd?.add(Duration(hours: _extraHours));

  String get _extensionTimeLabel {
    final start = _currentEnd;
    final end = _newEnd;
    if (start == null || end == null) return 'No data';
    final fmt = DateFormat('h:mm a');
    return '${fmt.format(start)}  →  ${fmt.format(end)}';
  }

  String get _newEndLabel {
    final end = _newEnd;
    if (end == null) return 'No data';
    return DateFormat('h:mm a').format(end);
  }

  void _setHours(int h) {
    if (_isSubmitting) return;
    final clamped = h.clamp(1, _maxExtraHours);
    if (clamped != _extraHours) {
      setState(() => _extraHours = clamped);
    }
  }

  String _extractApiError(dynamic response, String fallback) {
    if (response is Map) {
      final errors = response['errors'];
      if (errors is Map && errors.values.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          final msg = firstError.first?.toString().trim();
          if (msg != null && msg.isNotEmpty) return msg;
        } else if (firstError != null) {
          final msg = firstError.toString().trim();
          if (msg.isNotEmpty) return msg;
        }
      }
      final msg = (response['message'] ?? response['error'])?.toString().trim();
      if (msg != null && msg.isNotEmpty) return msg;
    }
    return fallback;
  }

  Future<void> _proceedToPayment() async {
    if (_isSubmitting) return;

    // Reuse already-created pending extension booking if hours haven't changed.
    if (_createdExtensionBooking != null && _createdForHours == _extraHours) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RefereeExtendPaymentScreen(
            originalBooking: _b,
            extensionBooking: _createdExtensionBooking!,
            extraHours: _extraHours,
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final targetId = _b.bookingId ?? _b.id;
      final response = await UserApis().extendRefereeBooking(
        targetId,
        additionalHours: _extraHours,
      );

      if (!mounted) return;

      if (response is! Map || response['success'] != true) {
        final errMsg = _extractApiError(
          response,
          'Could not create extension booking. Please try again.',
        );
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errMsg)));
        return;
      }

      final data = response['data'];
      if (data is! Map) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Extension booking response is incomplete.'),
          ),
        );
        return;
      }

      final extensionBooking = RefereeBookingReceipt.fromJson(
        Map<String, dynamic>.from(data),
        serverMessage: response['message']?.toString(),
      );

      setState(() {
        _isSubmitting = false;
        _createdExtensionBooking = extensionBooking;
        _createdForHours = _extraHours;
      });

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RefereeExtendPaymentScreen(
            originalBooking: _b,
            extensionBooking: extensionBooking,
            extraHours: _extraHours,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not create extension booking. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final refName =
        _b.refereeName ??
        _b.selectedRefereeName ??
        (_b.refereeAssignmentPending ? 'To Be Assigned' : 'No data');
    final sport = _b.sportName ?? 'No data';
    final statusText = _ExtendStatusHelper.label(_b);
    final statusColor = _ExtendStatusHelper.color(_b);

    return PopScope(
      canPop: !_isSubmitting,
      child: Scaffold(
        backgroundColor: _pageBg,
        body: ColoredBox(
          color: _pageBg,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Row(
                    children: [
                      GlassBackButton(
                        onTap: _isSubmitting
                            ? () {}
                            : () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Extend Booking',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      const _ExtendStepperBar(activeStep: 1),
                      const SizedBox(height: 14),

                      // Referee Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF281534), Color(0xFF191224)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF3E224F)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Referee  •  ${_b.bookingNumber.isNotEmpty ? _b.bookingNumber : 'No data'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white54,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 13,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statusText,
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
                                _ExtendRefereeAvatar(
                                  name: refName,
                                  photoUrl:
                                      _b.refereePhoto ??
                                      _b.selectedRefereePhoto,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        refName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.quicksand(
                                          color: _pink,
                                          fontSize: 16,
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
                      const SizedBox(height: 12),

                      // Scheduled Details Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF171612),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF5A4824)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scheduled Details',
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _KeyValueRow(
                              label: 'Date',
                              value: _b.formattedDateLabel ?? 'No data',
                            ),
                            const SizedBox(height: 6),
                            _KeyValueRow(
                              label: 'Start Time',
                              value: _b.formattedStartTimeLabel ?? 'No data',
                            ),
                            const SizedBox(height: 6),
                            _KeyValueRow(
                              label: 'Booking',
                              value: _b.formattedDurationLabel ?? 'No data',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // How many extra hours? Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF101822),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF2B6B99)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'How many extra hours?',
                              style: GoogleFonts.quicksand(
                                color: _blue,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Hourly rate ${_formatInr(_hourlyRate)}',
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                for (int h = 1; h <= _maxExtraHours; h++) ...[
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _setHours(h),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _extraHours == h
                                              ? const Color(0xFF232118)
                                              : const Color(0xFF161C24),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: _extraHours == h
                                                ? _gold
                                                : const Color(0xFF252D38),
                                            width: _extraHours == h ? 1.4 : 1,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              '+$h',
                                              style: GoogleFonts.quicksand(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              _formatInr(_hourlyRate * h),
                                              style: GoogleFonts.quicksand(
                                                color: Colors.white54,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (h < _maxExtraHours)
                                    const SizedBox(width: 8),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF181E27),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _setHours(_extraHours - 1),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF242B35),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.remove_rounded,
                                        color: Colors.white70,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          '$_extraHours',
                                          style: GoogleFonts.quicksand(
                                            color: _gold,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          _extraHours == 1 ? 'Hour' : 'Hours',
                                          style: GoogleFonts.quicksand(
                                            color: Colors.white54,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _setHours(_extraHours + 1),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _gold,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.add_rounded,
                                        color: Colors.black,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '* $refName is free until $_newEndLabel, up to $_maxExtraHours more hours.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Extension Pricing Breakdown Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF252A33)),
                        ),
                        child: Column(
                          children: [
                            _KeyValueRow(
                              label: 'Extension Time',
                              value: _extensionTimeLabel,
                              valueColor: _mint,
                            ),
                            const SizedBox(height: 8),
                            _KeyValueRow(
                              label: 'Referee Fee x $_extraHours',
                              value: _formatInr(_extensionRefereeFee),
                            ),
                            const SizedBox(height: 8),
                            _KeyValueRow(
                              label: 'Platform Fee',
                              value: _formatInr(_extensionPlatformFee),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(
                                color: Color(0xFF2A3140),
                                height: 1,
                              ),
                            ),
                            _KeyValueRow(
                              label: 'Total Paid',
                              value: _formatInr(_extensionTotal),
                              labelColor: Colors.white,
                              valueColor: _gold,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                  child: GestureDetector(
                    onTap: _proceedToPayment,
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: AppColors.bannerGradient,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFFFF7A1E,
                            ).withValues(alpha: 0.4),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Proceed To Payment',
                              style: GoogleFonts.quicksand(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 2 of the Extend Booking flow (`Pay For Extension`), which initiates
/// and verifies payment on the newly created extension booking.
class RefereeExtendPaymentScreen extends StatefulWidget {
  const RefereeExtendPaymentScreen({
    super.key,
    required this.originalBooking,
    required this.extensionBooking,
    required this.extraHours,
  });

  final RefereeBookingReceipt originalBooking;
  final RefereeBookingReceipt extensionBooking;
  final int extraHours;

  @override
  State<RefereeExtendPaymentScreen> createState() =>
      _RefereeExtendPaymentScreenState();
}

class _RefereeExtendPaymentScreenState
    extends State<RefereeExtendPaymentScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFF0B429);
  static const _pink = Color(0xFFE056C1);
  static const _card = Color(0xFF141820);

  int _tab = 1;
  int _method = 0;
  bool _isPaying = false;

  RefereeBookingReceipt get _orig => widget.originalBooking;
  RefereeBookingReceipt get _ext => widget.extensionBooking;

  String get _extensionTimeLabel {
    final start = (_ext.scheduledStartAt ?? _orig.scheduledEndAt)?.toLocal();
    final end =
        _ext.scheduledEndAt?.toLocal() ??
        start?.add(Duration(hours: widget.extraHours));
    if (start == null || end == null) return 'No data';
    final fmt = DateFormat('h:mm a');
    return '${fmt.format(start)}  →  ${fmt.format(end)}';
  }

  String _extractApiError(dynamic response, String fallback) {
    if (response is Map) {
      final errors = response['errors'];
      if (errors is Map && errors.values.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          final msg = firstError.first?.toString().trim();
          if (msg != null && msg.isNotEmpty) return msg;
        } else if (firstError != null) {
          final msg = firstError.toString().trim();
          if (msg.isNotEmpty) return msg;
        }
      }
      final msg = (response['message'] ?? response['error'])?.toString().trim();
      if (msg != null && msg.isNotEmpty) return msg;
    }
    return fallback;
  }

  Future<void> _pay() async {
    if (_isPaying) return;
    setState(() => _isPaying = true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (_) => const _ExtendProcessingDialog(),
    );

    try {
      final bookingId = _ext.bookingId ?? _ext.id;
      final paymentMethod = _tab == 0 ? 'CARD' : 'UPI';
      final idempotencyKey = 'mock-$bookingId';

      // 1. Initiate payment for the extension booking
      final initResponse = await UserApis().initiateRefereePayment(bookingId, {
        'payment_method': paymentMethod,
        'idempotency_key': idempotencyKey,
      });

      if (initResponse is! Map || initResponse['success'] != true) {
        throw FormatException(
          _extractApiError(
            initResponse,
            'Failed to initiate payment. Please try again.',
          ),
        );
      }

      final initData = initResponse['data'] is Map
          ? Map<String, dynamic>.from(initResponse['data'] as Map)
          : <String, dynamic>{};
      final paymentMap = initData['payment'] is Map
          ? Map<String, dynamic>.from(initData['payment'] as Map)
          : <String, dynamic>{};

      final paymentId =
          (paymentMap['gateway_payment_id'] ??
                  paymentMap['payment_id'] ??
                  initData['payment_id'])
              ?.toString()
              .trim();
      final transactionId =
          (paymentMap['gateway_transaction_id'] ??
                  paymentMap['transaction_id'] ??
                  initData['transaction_id'])
              ?.toString()
              .trim();

      if (paymentId == null ||
          paymentId.isEmpty ||
          transactionId == null ||
          transactionId.isEmpty) {
        throw const FormatException(
          'Invalid payment details received from server.',
        );
      }

      // 2. Verify payment for the extension booking
      final verifyResponse = await UserApis().verifyRefereePayment(bookingId, {
        'payment_id': paymentId,
        'transaction_id': transactionId,
      });

      if (verifyResponse is! Map || verifyResponse['success'] != true) {
        throw FormatException(
          _extractApiError(
            verifyResponse,
            'Failed to verify payment. Please try again.',
          ),
        );
      }

      final verifyData = verifyResponse['data'] is Map
          ? Map<String, dynamic>.from(verifyResponse['data'] as Map)
          : initData;

      final verifiedBooking = RefereeBookingReceipt.fromJson(
        verifyData,
        serverMessage: (verifyResponse['message'] ?? initResponse['message'])
            ?.toString(),
      );

      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);

      // Clear the extend wizard & details stack so Back goes to Home / Bookings.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => RefereeBookingExtendedScreen(
            originalBooking: _orig,
            extensionBooking: verifiedBooking,
            extraHours: widget.extraHours,
            paidVia: paymentMethod,
          ),
        ),
        (route) => route.isFirst,
      );
    } on FormatException catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment could not be completed. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final refName =
        _ext.refereeName ??
        _ext.selectedRefereeName ??
        _orig.refereeName ??
        _orig.selectedRefereeName ??
        (_ext.refereeAssignmentPending ? 'To Be Assigned' : 'No data');
    final refPhoto =
        _ext.refereePhoto ??
        _ext.selectedRefereePhoto ??
        _orig.refereePhoto ??
        _orig.selectedRefereePhoto;
    final sport = _ext.sportName ?? _orig.sportName ?? 'No data';
    final statusText = _ExtendStatusHelper.label(_ext);
    final statusColor = _ExtendStatusHelper.color(_ext);
    final venue = _ext.venueName ?? _orig.venueName ?? 'No data';
    final dateLabel =
        _ext.formattedDateLabel ?? _orig.formattedDateLabel ?? 'No data';
    final teamLabel = _ext.teamName ?? _orig.teamName ?? 'No data';

    return PopScope(
      canPop: !_isPaying,
      child: Scaffold(
        backgroundColor: _pageBg,
        body: ColoredBox(
          color: _pageBg,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Row(
                    children: [
                      GlassBackButton(
                        onTap: _isPaying
                            ? () {}
                            : () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Pay For Extension',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    children: [
                      const _ExtendStepperBar(activeStep: 2),
                      const SizedBox(height: 14),

                      // Referee + Venue Purple Card
                      Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF281534), Color(0xFF191224)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF3E224F)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Referee  •  ${_ext.bookingNumber.isNotEmpty ? _ext.bookingNumber : 'No data'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white54,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 13,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statusText,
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
                                _ExtendRefereeAvatar(
                                  name: refName,
                                  photoUrl: refPhoto,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        refName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.quicksand(
                                          color: _pink,
                                          fontSize: 16,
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
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(
                                color: Color(0xFF3A2444),
                                height: 1,
                              ),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    venue,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  dateLabel,
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text.rich(
                              TextSpan(
                                text: 'Team: ',
                                style: GoogleFonts.quicksand(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                                children: [
                                  TextSpan(
                                    text: teamLabel,
                                    style: GoogleFonts.quicksand(
                                      color: _mint,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Breakdown Card (matches design: Extension Time, Referee Fee, Platform Fee, Total Paid)
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFF252A33)),
                        ),
                        child: Column(
                          children: [
                            _KeyValueRow(
                              label: 'Extension Time',
                              value: _extensionTimeLabel,
                              valueColor: _mint,
                            ),
                            const SizedBox(height: 8),
                            _KeyValueRow(
                              label: 'Referee Fee x ${widget.extraHours}',
                              value: _ext.refereeFeeLabel,
                            ),
                            const SizedBox(height: 8),
                            _KeyValueRow(
                              label: 'Platform Fee',
                              value: _ext.platformFeeLabel,
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(
                                color: Color(0xFF2A3140),
                                height: 1,
                              ),
                            ),
                            _KeyValueRow(
                              label: 'Total Paid',
                              value: _ext.totalAmountLabel,
                              labelColor: Colors.white,
                              valueColor: _gold,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      Text(
                        'Select Your Payment Method',
                        style: GoogleFonts.quicksand(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _PaymentTabChip(
                              icon: Icons.credit_card_rounded,
                              label: 'Credit Card',
                              selected: _tab == 0,
                              onTap: () => setState(() => _tab = 0),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PaymentTabChip(
                              icon: Icons.account_balance_wallet_outlined,
                              label: 'Wallet',
                              selected: _tab == 1,
                              onTap: () => setState(() => _tab = 1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _PaymentOptionTile(
                        label: 'G Pay',
                        selected: _method == 0,
                        add: false,
                        onTap: () => setState(() => _method = 0),
                      ),
                      const SizedBox(height: 10),
                      _PaymentOptionTile(
                        label: 'Add UPI',
                        selected: false,
                        add: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 10),
                      _PaymentOptionTile(
                        label: 'Add New Wallet',
                        selected: false,
                        add: true,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 20),
                  child: GestureDetector(
                    onTap: _pay,
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: AppColors.bannerGradient,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFFFF7A1E,
                            ).withValues(alpha: 0.4),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Text(
                        'Pay ${_ext.totalAmountLabel}',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen 3 of the Extend Booking flow (`BOOKING EXTENDED!`).
class RefereeBookingExtendedScreen extends StatelessWidget {
  const RefereeBookingExtendedScreen({
    super.key,
    required this.originalBooking,
    required this.extensionBooking,
    required this.extraHours,
    required this.paidVia,
  });

  final RefereeBookingReceipt originalBooking;
  final RefereeBookingReceipt extensionBooking;
  final int extraHours;
  final String paidVia;

  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFF0B429);

  int get _totalHours {
    final baseMins = originalBooking.durationMinutes ?? 0;
    final extMins = extensionBooking.durationMinutes ?? (extraHours * 60);
    return ((baseMins + extMins) / 60).ceil();
  }

  String get _newEndTimeLabel {
    final end =
        extensionBooking.scheduledEndAt?.toLocal() ??
        originalBooking.scheduledEndAt?.toLocal().add(
          Duration(hours: extraHours),
        );
    if (end == null) return 'No data';
    return DateFormat('h:mm a').format(end);
  }

  void _backToHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _viewMyBookings(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RefereeHubScreen()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final refName =
        extensionBooking.refereeName ??
        extensionBooking.selectedRefereeName ??
        originalBooking.refereeName ??
        originalBooking.selectedRefereeName ??
        (extensionBooking.refereeAssignmentPending
            ? 'To Be Assigned'
            : 'No data');
    final sport =
        extensionBooking.sportName ?? originalBooking.sportName ?? 'No data';
    final statusLabel = _ExtendStatusHelper.confirmedLabel(extensionBooking);
    final extIdValue = (extensionBooking.bookingId ?? extensionBooking.id) > 0
        ? 'EXT-${extensionBooking.bookingId ?? extensionBooking.id}'
        : 'No data';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToHome(context);
      },
      child: Scaffold(
        backgroundColor: _pageBg,
        body: ColoredBox(
          color: _pageBg,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GlassBackButton(onTap: () => _backToHome(context)),
                ),
                const SizedBox(height: 18),

                // Celebration Hero Card
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 34, 20, 28),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C2028),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFF252A33)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 108,
                        height: 108,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E333C),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Text('🎉', style: TextStyle(fontSize: 54)),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'BOOKING EXTENDED!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          text: '$refName will stay until ',
                          style: GoogleFonts.quicksand(
                            color: Colors.white70,
                            fontSize: 13.5,
                          ),
                          children: [
                            TextSpan(
                              text: '$_newEndTimeLabel.',
                              style: GoogleFonts.quicksand(
                                color: _mint,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Booking ID + Status Card
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141820),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF252A33)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              extensionBooking.bookingNumber.isNotEmpty
                                  ? extensionBooking.bookingNumber
                                  : 'No data',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              sport,
                              style: GoogleFonts.quicksand(
                                color: _mint,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: _mint,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusLabel,
                        style: GoogleFonts.quicksand(
                          color: _mint,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Scheduled Details Card (matches design: Extension, New End Time, Total Booked Time, Amount Paid, Paid Via, Extension ID)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141820),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF252A33)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scheduled Details',
                        style: GoogleFonts.quicksand(
                          color: Colors.white70,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _KeyValueRow(
                        label: 'Extension',
                        value:
                            '+$extraHours ${extraHours == 1 ? 'hour' : 'hours'}',
                      ),
                      const SizedBox(height: 8),
                      _KeyValueRow(
                        label: 'New End Time',
                        value: _newEndTimeLabel,
                      ),
                      const SizedBox(height: 8),
                      _KeyValueRow(
                        label: 'Total Booked Time',
                        value:
                            '$_totalHours ${_totalHours == 1 ? 'hour' : 'hours'}',
                      ),
                      const SizedBox(height: 8),
                      _KeyValueRow(
                        label: 'Amount Paid',
                        value: extensionBooking.totalAmountLabel,
                      ),
                      const SizedBox(height: 8),
                      _KeyValueRow(
                        label: 'Paid Via',
                        value: extensionBooking.paymentMethod ?? paidVia,
                      ),
                      const SizedBox(height: 8),
                      _KeyValueRow(label: 'Extension ID', value: extIdValue),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Notice Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C170D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF5A4824)),
                  ),
                  child: Text(
                    '* $refName has been notified of the new end time.',
                    style: GoogleFonts.quicksand(
                      color: _gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // View My Bookings Button
                Center(
                  child: GestureDetector(
                    onTap: () => _viewMyBookings(context),
                    child: Container(
                      width: 260,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _gold, width: 1.3),
                      ),
                      child: Text(
                        'View My Bookings',
                        style: GoogleFonts.quicksand(
                          color: _gold,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Back to Home Button
                Center(
                  child: GestureDetector(
                    onTap: () => _backToHome(context),
                    child: Container(
                      width: 170,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F242D),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF252A33)),
                      ),
                      child: Text(
                        'Back to Home',
                        style: GoogleFonts.quicksand(
                          color: Colors.white70,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExtendProcessingDialog extends StatelessWidget {
  const _ExtendProcessingDialog();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 270,
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
            decoration: BoxDecoration(
              color: const Color(0xFF141820),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF252A33)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Color(0xFF3DDC97),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Processing extension payment…',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Please wait while we verify your payment and notify the referee.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(
                    color: Colors.white54,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExtendStepperBar extends StatelessWidget {
  const _ExtendStepperBar({required this.activeStep});

  final int activeStep;

  static const _gold = Color(0xFFF0B429);

  @override
  Widget build(BuildContext context) {
    Widget step(int num, String label) {
      final active = activeStep >= num;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? _gold : Colors.transparent,
              shape: BoxShape.circle,
              border: active ? null : Border.all(color: Colors.white38),
            ),
            child: Text(
              '$num',
              style: GoogleFonts.quicksand(
                color: active ? Colors.black : Colors.white54,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.quicksand(
              color: active ? _gold : Colors.white38,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF18141E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2D2238)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          step(1, 'Hours'),
          Icon(
            Icons.arrow_forward_rounded,
            size: 13,
            color: activeStep >= 2 ? _gold : Colors.white24,
          ),
          step(2, 'Confirmed'),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 13,
            color: Colors.white24,
          ),
          step(3, 'Confirmed'),
        ],
      ),
    );
  }
}

class _ExtendRefereeAvatar extends StatelessWidget {
  const _ExtendRefereeAvatar({required this.name, this.photoUrl});

  final String name;
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final parts = trimmed.split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.elementAt(1)[0]}'
        : (trimmed.isNotEmpty ? trimmed[0] : 'R');

    final fallback = Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      color: const Color(0xFF2A241C),
      child: Text(
        initials.toUpperCase(),
        style: GoogleFonts.quicksand(
          color: AppColors.amberAccent,
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    final url = photoUrl?.trim();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url != null && url.isNotEmpty
          ? Image.network(
              url,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          : fallback,
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.labelColor = Colors.white54,
    this.valueColor = Colors.white,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(
            color: labelColor,
            fontSize: bold ? 14.5 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.quicksand(
              color: valueColor,
              fontSize: bold ? 15.5 : 13.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentTabChip extends StatelessWidget {
  const _PaymentTabChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F28),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF3A4250) : const Color(0xFF252A33),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white70, size: 17),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.label,
    required this.selected,
    required this.add,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool add;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F28),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (add)
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white70,
                  size: 16,
                ),
              )
            else
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFFF6A33)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: selected ? null : Border.all(color: Colors.white24),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 14,
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _ExtendStatusHelper {
  static String titleCase(String? raw) {
    final s = (raw ?? '').trim();
    if (s.isEmpty) return 'No data';
    if (s.contains(' ') || s != s.toUpperCase()) return s;
    return s
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0]}${w.substring(1).toLowerCase()}')
        .join(' ');
  }

  static String label(RefereeBookingReceipt b) =>
      titleCase(b.displayStatus ?? b.bookingStatus);

  static String confirmedLabel(RefereeBookingReceipt b) {
    final payment = b.paymentStatus.toUpperCase();
    final status = (b.displayStatus ?? b.bookingStatus).toUpperCase();
    if (payment == 'PAID' ||
        payment == 'SUCCESS' ||
        status.contains('CONFIRMED') ||
        status.contains('SEARCHING') ||
        status.contains('ASSIGN')) {
      return 'Booking Confirmed';
    }
    return label(b);
  }

  static Color color(RefereeBookingReceipt b) {
    final s = '${b.displayStatus ?? b.bookingStatus} ${b.paymentStatus}'
        .toUpperCase();
    if (s.contains('EXPIRED') ||
        s.contains('CANCEL') ||
        s.contains('FAIL') ||
        s.contains('REJECT')) {
      return const Color(0xFFE35A4A);
    }
    if (s.contains('ONGOING') ||
        s.contains('IN_PROGRESS') ||
        s.contains('STARTED')) {
      return AppColors.infoBlue;
    }
    return AppColors.mintGreen;
  }
}
