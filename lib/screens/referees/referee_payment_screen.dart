import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/apiServices/user_api.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_back_button.dart';
import '../../models/referee_info.dart';
import 'create_referee_booking.dart';
import 'referee_booking_summary_screen.dart' show RefereeAvatar;
import 'referee_found_screen.dart';
import 'widgets/referee_venue_card.dart';

/// Payment for both flows.
///
/// * Quick Book: after paying, eligible referees nearby are notified.
/// * Browse: the chosen referee is booked.
class RefereePaymentScreen extends StatefulWidget {
  const RefereePaymentScreen({super.key, required this.draft});

  final RefereeBookingDraft draft;

  @override
  State<RefereePaymentScreen> createState() => _RefereePaymentScreenState();
}

class _RefereePaymentScreenState extends State<RefereePaymentScreen> {
  static const _pageBg = Color(0xFF0B0D12);
  static const _mint = Color(0xFF3DDC97);
  static const _gold = Color(0xFFE3B34A);
  static const _card = Color(0xFF141820);

  int _tab = 1;
  int _method = 0;
  bool _isPaying = false;

  bool get _isQuick => widget.draft.autoMatch || widget.draft.official == null;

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

    // Processing / matching loader.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (_) => _ProcessingDialog(isQuick: _isQuick),
    );

    try {
      var currentDraft = widget.draft;

      // Ensure we have a server booking ID for Quick or Direct before payment.
      if (currentDraft.booking == null) {
        currentDraft = await createQuickRefereeBooking(currentDraft);
      }

      final activeBooking = currentDraft.booking;
      if (activeBooking == null) {
        throw const FormatException(
          'Could not create the booking. Please try again.',
        );
      }

      final bookingId = activeBooking.bookingId ?? activeBooking.id;
      final paymentMethod = _tab == 0 ? 'CARD' : 'UPI';
      final idempotencyKey = 'mock-$bookingId';

      // 1. Initiate Mock Payment
      final initResponse = await UserApis().initiateRefereePayment(
        bookingId,
        {
          'payment_method': paymentMethod,
          'idempotency_key': idempotencyKey,
        },
      );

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

      final paymentId = (paymentMap['gateway_payment_id'] ??
              paymentMap['payment_id'] ??
              initData['payment_id'])
          ?.toString()
          .trim();
      final transactionId = (paymentMap['gateway_transaction_id'] ??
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

      // 2. Verify Mock Payment
      final verifyResponse = await UserApis().verifyRefereePayment(
        bookingId,
        {
          'payment_id': paymentId,
          'transaction_id': transactionId,
        },
      );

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

      final updatedReceipt = RefereeBookingReceipt.fromJson(
        verifyData,
        serverMessage:
            (verifyResponse['message'] ?? initResponse['message'])?.toString(),
      );

      RefereeOfficial? assignedOfficial = currentDraft.official;
      if (assignedOfficial == null && updatedReceipt.refereeName != null) {
        assignedOfficial = RefereeOfficial(
          id: updatedReceipt.refereeId ?? 0,
          name: updatedReceipt.refereeName!,
          sport: updatedReceipt.sportName ?? currentDraft.sport,
          experienceYears: 0,
          level: 'Not found',
          rating: 0,
          matches: 0,
          feePerMatchLabel: updatedReceipt.refereeFeeLabel,
          photoUrl: updatedReceipt.refereePhoto,
        );
      }

      final bookedDraft = currentDraft.copyWith(
        booking: updatedReceipt,
        official: assignedOfficial,
        sportId: updatedReceipt.sportId ?? currentDraft.sportId,
        sport: updatedReceipt.sportName ?? currentDraft.sport,
        venueName: updatedReceipt.venueName ?? currentDraft.venueName,
        city: updatedReceipt.city ?? currentDraft.city,
        dateLabel: updatedReceipt.formattedDateLabel ?? currentDraft.dateLabel,
        timeLabel:
            updatedReceipt.formattedStartTimeLabel ?? currentDraft.timeLabel,
        durationLabel:
            updatedReceipt.formattedDurationLabel ?? currentDraft.durationLabel,
      );

      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);

      // Clear the booking creation wizard stack so Back goes to Home.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => RefereeFoundScreen(draft: bookedDraft),
        ),
        (route) => route.isFirst,
      );
    } on FormatException catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // close loader
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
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
    final official = widget.draft.official;
    final booking = widget.draft.booking;
    final total = widget.draft.totalAmountLabel;
    final refereeLabel = booking?.refereeName ??
        (_isQuick ? 'To Be Assigned' : (official?.name ?? 'To Be Assigned'));

    return PopScope(
      canPop: !_isPaying,
      child: Scaffold(
        backgroundColor: _pageBg,
        body: ColoredBox(
          color: _pageBg,
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                    children: [
                      Row(
                        children: [
                          GlassBackButton(
                            onTap: _isPaying
                                ? () {}
                                : () => Navigator.of(context).pop(),
                          ),
                        const SizedBox(width: 10),
                        Text(
                          'Payment',
                          style: GoogleFonts.quicksand(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (!_isQuick && official != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2A1638), Color(0xFF1A1228)],
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Referee',
                              style: GoogleFonts.quicksand(
                                color: Colors.white54,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                RefereeAvatar(official: official, size: 52),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        official.name,
                                        style: GoogleFonts.quicksand(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        official.sport,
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
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: _mint,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    widget.draft.location,
                                    style: GoogleFonts.quicksand(
                                      color: Colors.white70,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    else
                      RefereeVenueCard(draft: widget.draft),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      decoration: BoxDecoration(
                        color: _card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF252A33)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                'Referee',
                                style: GoogleFonts.quicksand(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                refereeLabel,
                                style: GoogleFonts.quicksand(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: Color(0xFF2A3140), height: 1),
                          ),
                          Row(
                            children: [
                              Text(
                                'Total Amount',
                                style: GoogleFonts.quicksand(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                total,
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
                    const SizedBox(height: 20),
                    Text(
                      'Select Your Payment Method',
                      style: GoogleFonts.quicksand(
                        color: Colors.white54,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MethodTab(
                            icon: Icons.credit_card_rounded,
                            label: 'Credit Card',
                            selected: _tab == 0,
                            onTap: () => setState(() => _tab = 0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MethodTab(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Wallet',
                            selected: _tab == 1,
                            onTap: () => setState(() => _tab = 1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _OptionRow(
                      label: 'G Pay',
                      selected: _method == 0,
                      add: false,
                      onTap: () => setState(() => _method = 0),
                    ),
                    const SizedBox(height: 10),
                    _OptionRow(
                      label: 'Add UPI',
                      selected: false,
                      add: true,
                      onTap: () {},
                    ),
                    const SizedBox(height: 10),
                    _OptionRow(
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
                          color: const Color(0xFFFF7A1E).withValues(alpha: 0.4),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Text(
                      'Pay $total',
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

/// Loader shown while paying (and, for Quick Book, matching a referee).
class _ProcessingDialog extends StatelessWidget {
  const _ProcessingDialog({required this.isQuick});
  final bool isQuick;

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
                  isQuick
                      ? 'Finding a referee near you…'
                      : 'Processing payment…',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isQuick
                      ? 'Payment received. Sending your request to eligible referees.'
                      : 'Please wait while we confirm your booking.',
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

class _MethodTab extends StatelessWidget {
  const _MethodTab({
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
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F28),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF3A4250) : const Color(0xFF252A33),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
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
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F28),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: GoogleFonts.quicksand(
                color: Colors.white,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (add)
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white70,
                  size: 18,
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
